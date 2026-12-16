import 'dart:typed_data';

import '../../../../core/camera/camera_off_reason.dart';
import '../../../../core/camera/camera_source.dart';
import '../domain/liveness_session.dart';

sealed class SelfieState {
  const SelfieState();
}

final class SelfieCameraOff extends SelfieState {
  const SelfieCameraOff(this.reason);

  final CameraOffReason reason;
}

final class SelfieStarting extends SelfieState {
  const SelfieStarting();
}

/// The camera is on, waiting for the person to say they're ready. The time
/// for the first prompt hasn't started.
final class SelfieReady extends SelfieState {
  const SelfieReady(this.camera);

  final CameraSource camera;
}

/// Showing the prompts and watching the face.
final class SelfieChecking extends SelfieState {
  const SelfieChecking({required this.camera, required this.session});

  final CameraSource camera;
  final LivenessSession session;
}

/// Why a check didn't pass. Each one counts as a miss.
enum SelfieMiss { timedOut, faceLost, severalFaces }

final class SelfieMissed extends SelfieState {
  const SelfieMissed({required this.why, required this.triesLeft});

  final SelfieMiss why;
  final int triesLeft;
}

/// The check passed but the photo couldn't be taken. Not the person's fault,
/// so it isn't a miss.
final class SelfiePhotoFailed extends SelfieState {
  const SelfiePhotoFailed();
}

final class SelfiePassed extends SelfieState {
  const SelfiePassed(this.photo);

  /// Kept in memory only.
  final Uint8List photo;
}

final class SelfieCoolingDown extends SelfieState {
  const SelfieCoolingDown(this.until);

  final DateTime until;
}

final class SelfieDailyCap extends SelfieState {
  const SelfieDailyCap(this.until);

  final DateTime until;
}
