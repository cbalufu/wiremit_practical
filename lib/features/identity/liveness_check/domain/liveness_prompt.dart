import 'dart:math';

enum LivenessPrompt { turnLeft, turnRight, lookUp, lookDown, blink, smile }

/// Asked in every check, so both sides of the face are seen.
const List<LivenessPrompt> alwaysAsked = [
  LivenessPrompt.turnLeft,
  LivenessPrompt.turnRight,
];

/// One prompt is picked from each pair.
const List<List<LivenessPrompt>> oneOfEach = [
  [LivenessPrompt.lookUp, LivenessPrompt.lookDown],
  [LivenessPrompt.blink, LivenessPrompt.smile],
];

/// Picks the four prompts for one selfie check, in a random order.
///
/// Pass a seeded [random] to get the same order every time, as tests do.
List<LivenessPrompt> pickPrompts([Random? random]) {
  final rng = random ?? Random();
  return [
    ...alwaysAsked,
    for (final pair in oneOfEach) pair[rng.nextInt(pair.length)],
  ]..shuffle(rng);
}
