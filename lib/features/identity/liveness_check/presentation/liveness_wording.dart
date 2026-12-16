import '../domain/liveness_prompt.dart';

extension LivenessPromptWording on LivenessPrompt {
  /// Shown large over the camera, one at a time.
  ///
  /// Left and right are the person's own, not the mirrored preview's.
  String get instruction => switch (this) {
    LivenessPrompt.turnLeft => 'Turn your head to your left',
    LivenessPrompt.turnRight => 'Turn your head to your right',
    LivenessPrompt.lookUp => 'Look up',
    LivenessPrompt.lookDown => 'Look down',
    LivenessPrompt.blink => 'Blink slowly',
    LivenessPrompt.smile => 'Smile',
  };
}
