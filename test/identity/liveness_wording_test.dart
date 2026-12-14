import 'package:flutter_test/flutter_test.dart';
import 'package:wire/features/identity/liveness_check/domain/liveness_prompt.dart';
import 'package:wire/features/identity/liveness_check/presentation/liveness_wording.dart';

void main() {
  test('every prompt has its own instruction', () {
    final instructions = LivenessPrompt.values.map((p) => p.instruction);
    expect(instructions, everyElement(isNotEmpty));
    expect(instructions.toSet(), hasLength(LivenessPrompt.values.length));
  });

  test('left and right name the person\'s own side', () {
    expect(LivenessPrompt.turnLeft.instruction, contains('your left'));
    expect(LivenessPrompt.turnRight.instruction, contains('your right'));
  });
}
