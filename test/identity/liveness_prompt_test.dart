import 'package:flutter_test/flutter_test.dart';
import 'package:wire/features/identity/liveness_check/domain/liveness_prompt.dart';

void main() {
  group('pickPrompts', () {
    test('asks for four prompts', () {
      expect(pickPrompts(), hasLength(4));
    });

    test('always asks for a turn left and a turn right', () {
      final prompts = pickPrompts();
      expect(prompts, contains(LivenessPrompt.turnLeft));
      expect(prompts, contains(LivenessPrompt.turnRight));
    });

    test('asks for exactly one of look up or look down', () {
      final prompts = pickPrompts();
      final vertical = prompts.where(
        (p) => p == LivenessPrompt.lookUp || p == LivenessPrompt.lookDown,
      );
      expect(vertical, hasLength(1));
    });

    test('asks for exactly one of blink or smile', () {
      final prompts = pickPrompts();
      final face = prompts.where(
        (p) => p == LivenessPrompt.blink || p == LivenessPrompt.smile,
      );
      expect(face, hasLength(1));
    });

    test('does not always use the same order', () {
      final orders = {for (var i = 0; i < 50; i++) pickPrompts().join(',')};
      expect(orders.length, greaterThan(1));
    });
  });
}
