import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/attempt_limiter/attempt_access.dart';
import '../../../../core/attempt_limiter/attempt_limiter.dart';
import '../../../../core/camera/camera_off_reason.dart';
import '../../../../core/camera/camera_permission.dart';
import '../../../../core/camera/camera_source.dart';
import '../../../../core/clock/clock.dart';
import '../data/face_detector.dart';
import '../domain/face_reading.dart';
import '../domain/liveness_prompt.dart';
import '../domain/liveness_session.dart';
import 'selfie_state.dart';

/// Runs the selfie check: permission, the prompts, then the photo.
class SelfieViewModel extends Notifier<SelfieState> {
  CameraSource? _camera;
  StreamSubscription<FaceReading>? _readings;

  /// Goes up whenever the check moves on, so a late answer, such as a camera
  /// that was still opening, can tell it is no longer wanted.
  var _attempt = 0;
  var _pausedCamera = false;

  AttemptLimiter get _limiter =>
      ref.read(attemptLimiterProvider('identity').notifier);

  @override
  SelfieState build() {
    ref.onDispose(_release);
    unawaited(Future.microtask(_start));
    return const SelfieStarting();
  }

  /// Asks the phone for the camera. Call after explaining why.
  Future<void> allowCamera() async {
    final attempt = _begin(const SelfieStarting());
    final access = await ref.read(cameraPermissionProvider).request();
    if (!_isCurrent(attempt)) return;

    switch (access) {
      case CameraAccess.granted:
        await _openCamera(attempt);
      case CameraAccess.denied:
        state = const SelfieCameraOff(CameraOffReason.denied);
      case CameraAccess.blocked:
        state = const SelfieCameraOff(CameraOffReason.blocked);
    }
  }

  Future<void> openSettings() =>
      ref.read(cameraPermissionProvider).openSettings();

  /// Opens the camera again for a new check, with new prompts.
  Future<void> tryAgain() => _start();

  /// The camera belongs to whichever app is in front, so let it go. A check
  /// cut short this way isn't a miss.
  void pause() {
    if (state is! SelfieChecking && state is! SelfieReady) return;
    _begin(const SelfieStarting());
    _pausedCamera = true;
  }

  /// Back in front: start a new check, or see whether settings changed.
  Future<void> resume() async {
    if (_pausedCamera) return _start();

    final current = state;
    final blocked =
        current is SelfieCameraOff && current.reason == CameraOffReason.blocked;
    if (!blocked) return;
    final attempt = _attempt;
    final access = await ref.read(cameraPermissionProvider).check();
    if (_isCurrent(attempt) && access == CameraAccess.granted) await _start();
  }

  Future<void> _start() async {
    if (!ref.mounted) return;
    final attempt = _begin(const SelfieStarting());
    if (_blocked() case final SelfieState blocked) {
      state = blocked;
      return;
    }

    final access = await ref.read(cameraPermissionProvider).check();
    if (!_isCurrent(attempt)) return;

    switch (access) {
      case CameraAccess.granted:
        await _openCamera(attempt);
      case CameraAccess.denied:
        state = const SelfieCameraOff(CameraOffReason.notAsked);
      case CameraAccess.blocked:
        state = const SelfieCameraOff(CameraOffReason.blocked);
    }
  }

  Future<void> _openCamera(int attempt) async {
    final camera = await ref.read(openCameraProvider)(CameraFacing.front);
    if (!_isCurrent(attempt)) {
      await camera?.close();
      return;
    }
    if (camera == null) {
      state = const SelfieCameraOff(CameraOffReason.unavailable);
      return;
    }
    _camera = camera;
    state = SelfieReady(camera);
  }

  /// Shows the first prompt. Its time starts now.
  void start() {
    final current = state;
    if (current is! SelfieReady) return;

    final attempt = _attempt;
    state = SelfieChecking(
      camera: current.camera,
      session: LivenessSession.start(pickPrompts(), _now()),
    );
    _readings = ref
        .read(faceDetectorProvider)
        .watch(() => _session?.current ?? LivenessPrompt.turnLeft)
        .listen((reading) => _read(reading, attempt));
  }

  LivenessSession? get _session => switch (state) {
    SelfieChecking(:final session) => session,
    _ => null,
  };

  Future<void> _read(FaceReading reading, int attempt) async {
    final current = state;
    if (current is! SelfieChecking || !_isCurrent(attempt)) return;

    final session = current.session.read(reading, _now());
    state = SelfieChecking(camera: current.camera, session: session);
    if (!session.isOver) return;

    // Stop watching; the camera stays open for the photo.
    unawaited(_readings?.cancel());
    _readings = null;

    switch (session.outcome) {
      case LivenessOutcome.passed:
        await _takePhoto(current.camera, attempt);
      case LivenessOutcome.timedOut:
        await _miss(SelfieMiss.timedOut, attempt);
      case LivenessOutcome.failed:
        await _miss(switch (session.failure!) {
          LivenessFailure.faceLost => SelfieMiss.faceLost,
          LivenessFailure.severalFaces => SelfieMiss.severalFaces,
        }, attempt);
      case LivenessOutcome.inProgress:
        break;
    }
  }

  Future<void> _takePhoto(CameraSource camera, int attempt) async {
    final photo = await camera.takePhoto();
    if (!_isCurrent(attempt)) return;
    if (photo == null) {
      _begin(const SelfiePhotoFailed());
      return;
    }
    await _limiter.clear();
    if (_isCurrent(attempt)) _begin(SelfiePassed(photo));
  }

  Future<void> _miss(SelfieMiss why, int attempt) async {
    _release();
    await _limiter.miss();
    if (!ref.mounted) return;
    state = switch (_limiter.check()) {
      Allowed(:final triesLeft) => SelfieMissed(why: why, triesLeft: triesLeft),
      CoolingDown(:final until) => SelfieCoolingDown(until),
      DailyCap(:final until) => SelfieDailyCap(until),
    };
  }

  /// The state to show instead of a check, if no tries are left now.
  SelfieState? _blocked() => switch (_limiter.check()) {
    Allowed() => null,
    CoolingDown(:final until) => SelfieCoolingDown(until),
    DailyCap(:final until) => SelfieDailyCap(until),
  };

  DateTime _now() => ref.read(clockProvider)();

  /// Moves to [next], letting go of the camera and anything still running.
  int _begin(SelfieState next) {
    _release();
    state = next;
    return _attempt;
  }

  bool _isCurrent(int attempt) => ref.mounted && attempt == _attempt;

  void _release() {
    _attempt++;
    _pausedCamera = false;
    unawaited(_readings?.cancel());
    unawaited(_camera?.close());
    _readings = null;
    _camera = null;
  }
}

final selfieViewModelProvider =
    NotifierProvider.autoDispose<SelfieViewModel, SelfieState>(
      SelfieViewModel.new,
    );
