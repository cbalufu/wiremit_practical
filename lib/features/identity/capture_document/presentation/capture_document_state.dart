import '../../../../core/camera/camera_off_reason.dart';
import '../../../../core/camera/camera_source.dart';
import '../domain/document.dart';
import 'corner_scan.dart';

class CaptureDocumentState {
  const CaptureDocumentState({
    this.type = DocumentType.passport,
    this.stage = const CameraStarting(),
    this.uploadError,
  });

  final DocumentType type;
  final CaptureStage stage;

  /// Why the last file couldn't be used, until the next attempt.
  final UploadError? uploadError;
}

enum UploadError { tooLarge, wrongType, unreadable, cornerCutOff }

sealed class CaptureStage {
  const CaptureStage();
}

final class CameraOff extends CaptureStage {
  const CameraOff(this.reason);

  final CameraOffReason reason;
}

final class CameraStarting extends CaptureStage {
  const CameraStarting();
}

final class Scanning extends CaptureStage {
  const Scanning({
    required this.camera,
    this.scan = nothingFound,
    this.takingPhoto = false,
    this.photoFailed = false,
  });

  final CameraSource camera;
  final CornerScan scan;
  final bool takingPhoto;
  final bool photoFailed;

  bool get canTakePhoto => allCornersFound(scan) && !takingPhoto;
}

/// Choosing a file, then checking it.
final class Uploading extends CaptureStage {
  const Uploading();
}

final class Captured extends CaptureStage {
  const Captured(this.document);

  final CapturedDocument document;
}
