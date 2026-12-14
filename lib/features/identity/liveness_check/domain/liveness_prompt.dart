import 'dart:math';

enum LivenessPrompt { turnLeft, turnRight, lookUp, lookDown, blink, smile }

/// Picks the prompts for one selfie check, in a random order.
List<LivenessPrompt> pickPrompts() {
  final random = Random();
  final prompts = [
    LivenessPrompt.turnLeft,
    LivenessPrompt.turnRight,
    random.nextBool() ? LivenessPrompt.lookUp : LivenessPrompt.lookDown,
    random.nextBool() ? LivenessPrompt.blink : LivenessPrompt.smile,
  ];
  prompts.shuffle(random);
  return prompts;
}
