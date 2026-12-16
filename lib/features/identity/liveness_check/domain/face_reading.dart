import 'liveness_prompt.dart';

/// What the face detector saw in one camera frame.
sealed class FaceReading {
  const FaceReading();
}

/// One face, in [pose]; null means looking straight ahead.
final class OneFace extends FaceReading {
  const OneFace([this.pose]);

  final LivenessPrompt? pose;
}

final class NoFace extends FaceReading {
  const NoFace();
}

final class SeveralFaces extends FaceReading {
  const SeveralFaces();
}
