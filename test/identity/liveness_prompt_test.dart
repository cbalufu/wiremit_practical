import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:wire/features/identity/liveness_check/domain/liveness_prompt.dart';

/// Every rule is checked against this many seeded orders, not one lucky draw.
const _seeds = 200;

List<List<LivenessPrompt>> _manyPicks() => [
  for (var seed = 0; seed < _seeds; seed++) pickPrompts(Random(seed)),
];

int _countOf(List<LivenessPrompt> prompts, Set<LivenessPrompt> pool) =>
    prompts.where(pool.contains).length;

void main() {
  group('pickPrompts', () {
    test('asks for four different prompts', () {
      for (final prompts in _manyPicks()) {
        expect(prompts, hasLength(4));
        expect(prompts.toSet(), hasLength(4));
      }
    });

    test('always asks for a turn left and a turn right', () {
      for (final prompts in _manyPicks()) {
        expect(prompts, containsAll(alwaysAsked));
      }
    });

    test('asks for exactly one of look up or look down', () {
      for (final prompts in _manyPicks()) {
        expect(
          _countOf(prompts, {LivenessPrompt.lookUp, LivenessPrompt.lookDown}),
          1,
        );
      }
    });

    test('asks for exactly one of blink or smile', () {
      for (final prompts in _manyPicks()) {
        expect(
          _countOf(prompts, {LivenessPrompt.blink, LivenessPrompt.smile}),
          1,
        );
      }
    });

    test('uses every prompt across many checks', () {
      final seen = _manyPicks().expand((p) => p).toSet();
      expect(seen, LivenessPrompt.values.toSet());
    });

    test('puts any prompt first, not always the same one', () {
      final firsts = _manyPicks().map((p) => p.first).toSet();
      expect(firsts, LivenessPrompt.values.toSet());
    });

    test('gives the same order for the same seed', () {
      expect(pickPrompts(Random(7)), pickPrompts(Random(7)));
    });

    test('works without a seed', () {
      expect(pickPrompts(), hasLength(4));
    });
  });
}
