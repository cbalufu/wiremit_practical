import 'package:flutter_test/flutter_test.dart';
import 'package:wire/features/identity/liveness_check/domain/liveness_prompt.dart';
import 'package:wire/features/identity/liveness_check/domain/liveness_session.dart';

final _start = DateTime(2026, 12, 14, 10);

DateTime _at(int ms) => _start.add(Duration(milliseconds: ms));

const _prompts = [
  LivenessPrompt.turnLeft,
  LivenessPrompt.lookUp,
  LivenessPrompt.turnRight,
  LivenessPrompt.smile,
];

void main() {
  group('LivenessSession', () {
    test('starts on the first prompt', () {
      final session = LivenessSession.start(_prompts, _start);
      expect(session.current, LivenessPrompt.turnLeft);
      expect(session.outcome, LivenessOutcome.inProgress);
    });

    test('passes once every prompt is done in order', () {
      var session = LivenessSession.start(_prompts, _start);
      var ms = 0;
      for (final prompt in _prompts) {
        ms += 1000;
        session = session.read(prompt, _at(ms));
      }
      expect(session.outcome, LivenessOutcome.passed);
    });

    test('ignores a pose that was not asked for', () {
      final session = LivenessSession.start(
        _prompts,
        _start,
      ).read(LivenessPrompt.turnRight, _at(500));
      expect(session.current, LivenessPrompt.turnLeft);
      expect(session.outcome, LivenessOutcome.inProgress);
    });

    test('times out when a prompt is not done in time', () {
      final session = LivenessSession.start(_prompts, _start).read(
        null,
        _start.add(LivenessSession.promptTimeout + const Duration(seconds: 1)),
      );
      expect(session.outcome, LivenessOutcome.timedOut);
    });

    test('gives each prompt its own time limit', () {
      final late = LivenessSession.promptTimeout - const Duration(seconds: 1);
      var session = LivenessSession.start(_prompts, _start);
      session = session.read(LivenessPrompt.turnLeft, _start.add(late));
      session = session.read(LivenessPrompt.lookUp, _start.add(late * 2));
      expect(session.current, LivenessPrompt.turnRight);
      expect(session.outcome, LivenessOutcome.inProgress);
    });

    test('ignores readings once it has ended', () {
      final ended = LivenessSession.start(_prompts, _start).read(
        null,
        _start.add(LivenessSession.promptTimeout + const Duration(seconds: 1)),
      );
      expect(
        ended.read(LivenessPrompt.turnLeft, _at(20000)).outcome,
        LivenessOutcome.timedOut,
      );
    });
  });
}
