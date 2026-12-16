import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/camera/camera_off_reason.dart';
import '../../../../core/camera/camera_permission.dart';
import '../../../../core/camera/camera_source.dart';
import '../../../../core/debug/identity_check_mode.dart';
import '../data/document_picker.dart';
import '../domain/document.dart';
import '../domain/document_file_check.dart';
import 'capture_document_state.dart';
import 'corner_scan.dart';

/// Runs the document step: permission, finding the corners, then a photo or an
/// uploaded file.
class CaptureDocumentViewModel extends Notifier<CaptureDocumentState> {
  CameraSource? _camera;
  StreamSubscription<CornerScan>? _scan;

  /// Goes up whenever the person moves on, so an answer that arrives late, such
  /// as a camera that was still opening, can tell it is no longer wanted.
  var _attempt = 0;
  var _pausedCamera = false;

  @override
  CaptureDocumentState build() {
    ref.onDispose(_release);
    unawaited(Future.microtask(_start));
    return const CaptureDocumentState();
  }

  void selectType(DocumentType type) {
    if (type == state.type) return;
    final stage = state.stage;
    state = CaptureDocumentState(type: type, stage: stage);
    // A different document has different corners to find.
    if (stage is Scanning && !stage.takingPhoto) _findCorners(stage.camera);
  }

  /// Asks the phone for the camera. Call after explaining why.
  Future<void> allowCamera() async {
    final attempt = _begin(const CameraStarting());
    final access = await ref.read(cameraPermissionProvider).request();
    if (!_isCurrent(attempt)) return;

    switch (access) {
      case CameraAccess.granted:
        await _openCamera(attempt);
      case CameraAccess.denied:
        _show(const CameraOff(CameraOffReason.denied));
      case CameraAccess.blocked:
        _show(const CameraOff(CameraOffReason.blocked));
    }
  }

  Future<void> openSettings() =>
      ref.read(cameraPermissionProvider).openSettings();

  /// Starts again after a retake, a camera that failed, or a trip to settings.
  Future<void> restart() => _start();

  Future<void> takePhoto() async {
    final stage = state.stage;
    if (stage is! Scanning || !stage.canTakePhoto) return;

    final attempt = _attempt;
    _show(Scanning(camera: stage.camera, scan: stage.scan, takingPhoto: true));
    final bytes = await stage.camera.takePhoto();
    if (!_isCurrent(attempt)) return;

    final format = bytes == null ? null : documentFormatOf(bytes);
    if (bytes == null || format == null) {
      _show(
        Scanning(camera: stage.camera, scan: stage.scan, photoFailed: true),
      );
      return;
    }
    _begin(
      Captured(
        CapturedDocument(type: state.type, format: format, bytes: bytes),
      ),
    );
  }

  Future<void> upload() async {
    final before = state.stage;
    if (before is Uploading) return;
    final attempt = _begin(const Uploading());

    final PickedFile? file;
    try {
      file = await ref.read(pickDocumentProvider)();
    } on UnreadableFile {
      if (_isCurrent(attempt)) {
        await _giveUpUpload(before, UploadError.unreadable);
      }
      return;
    }
    if (!_isCurrent(attempt)) return;
    if (file == null) return _giveUpUpload(before, null);

    final problem = checkDocumentFile(file.bytes);
    if (problem != null) {
      return _giveUpUpload(before, switch (problem) {
        DocumentFileProblem.tooLarge => UploadError.tooLarge,
        DocumentFileProblem.wrongType => UploadError.wrongType,
      });
    }

    // The same corner check as the camera.
    final scan = await _checkCorners();
    if (!_isCurrent(attempt)) return;
    if (scan.cutOff != null) {
      return _giveUpUpload(before, UploadError.cornerCutOff);
    }

    _show(
      Captured(
        CapturedDocument(
          type: state.type,
          format: documentFormatOf(file.bytes)!,
          bytes: file.bytes,
          fileName: file.name,
        ),
      ),
    );
  }

  /// The camera belongs to whichever app is in front, so let it go.
  void pause() {
    if (state.stage is! Scanning) return;
    _begin(const CameraStarting());
    _pausedCamera = true;
  }

  /// Back in front: reopen the camera, or see whether settings changed.
  Future<void> resume() async {
    if (_pausedCamera) return _start();

    final stage = state.stage;
    final blocked =
        stage is CameraOff && stage.reason == CameraOffReason.blocked;
    if (!blocked) return;
    final attempt = _attempt;
    final access = await ref.read(cameraPermissionProvider).check();
    if (_isCurrent(attempt) && access == CameraAccess.granted) await _start();
  }

  Future<void> _start() async {
    if (!ref.mounted) return;
    final attempt = _begin(const CameraStarting());
    final access = await ref.read(cameraPermissionProvider).check();
    if (!_isCurrent(attempt)) return;

    switch (access) {
      case CameraAccess.granted:
        await _openCamera(attempt);
      case CameraAccess.denied:
        _show(const CameraOff(CameraOffReason.notAsked));
      case CameraAccess.blocked:
        _show(const CameraOff(CameraOffReason.blocked));
    }
  }

  Future<void> _openCamera(int attempt) async {
    final camera = await ref.read(openCameraProvider)(CameraFacing.back);
    if (!_isCurrent(attempt)) {
      await camera?.close();
      return;
    }
    if (camera == null) {
      _show(const CameraOff(CameraOffReason.unavailable));
      return;
    }
    _camera = camera;
    _findCorners(camera);
  }

  void _findCorners(CameraSource camera) {
    unawaited(_scan?.cancel());
    _show(Scanning(camera: camera));
    _scan = _newScan().listen(
      (scan) => _show(Scanning(camera: camera, scan: scan)),
    );
  }

  /// Waits for the scan to make up its mind. Moving on cancels the scan, and
  /// then no answer ever comes.
  Future<CornerScan> _checkCorners() {
    final answer = Completer<CornerScan>();
    _scan = _newScan().listen((scan) {
      if (scan.cutOff != null || allCornersFound(scan)) answer.complete(scan);
    });
    return answer.future;
  }

  Stream<CornerScan> _newScan() => simulatedCornerScan(
    cutOff:
        ref.read(identityCheckModeProvider) == IdentityCheckMode.cornerCutOff,
  );

  /// Returns to where the upload started. [error] says why, if it failed.
  Future<void> _giveUpUpload(CaptureStage before, UploadError? error) async {
    final stayOff = before is CameraOff;
    _show(stayOff ? before : const CameraStarting(), error: error);
    if (!stayOff) await _start();
  }

  /// Moves to [stage], letting go of the camera and anything still running.
  int _begin(CaptureStage stage) {
    _release();
    _show(stage);
    return _attempt;
  }

  bool _isCurrent(int attempt) => ref.mounted && attempt == _attempt;

  void _release() {
    _attempt++;
    _pausedCamera = false;
    unawaited(_scan?.cancel());
    unawaited(_camera?.close());
    _scan = null;
    _camera = null;
  }

  void _show(CaptureStage stage, {UploadError? error}) {
    state = CaptureDocumentState(
      type: state.type,
      stage: stage,
      // Corners turning up shouldn't wipe a message still being read.
      uploadError: error ?? (stage is Uploading ? null : state.uploadError),
    );
  }
}

final captureDocumentViewModelProvider =
    NotifierProvider.autoDispose<
      CaptureDocumentViewModel,
      CaptureDocumentState
    >(CaptureDocumentViewModel.new);
