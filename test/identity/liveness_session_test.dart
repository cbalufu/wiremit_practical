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

/// Holds [pose] from [fromMs] for exactly as long as a pass needs.
LivenessSession _hold(
  LivenessSession session,
  LivenessPrompt pose,
  int fromMs,
) => session
    .read(pose, _at(fromMs))
    .read(pose, _at(fromMs + LivenessSession.holdFor.inMilliseconds));

void main() {
  group('LivenessSession', () {
    test('starts on the first prompt', () {
      final session = LivenessSession.start(_prompts, _start);
      expect(session.current, LivenessPrompt.turnLeft);
      expect(session.outcome, LivenessOutcome.inProgress);
    });

    test('passes once every prompt is held in order', () {
      var session = LivenessSession.start(_prompts, _start);
      var ms = 0;
      for (final prompt in _prompts) {
        session = _hold(session, prompt, ms += 500);
      }
      expect(session.outcome, LivenessOutcome.passed);
    });

    test('does not count a pose that is not held long enough', () {
      final hold = LivenessSession.holdFor.inMilliseconds;
      final session = LivenessSession.start(_prompts, _start)
          .read(LivenessPrompt.turnLeft, _at(0))
          .read(LivenessPrompt.turnLeft, _at(hold - 100));
      expect(session.current, LivenessPrompt.turnLeft);
    });

    test('starts the hold again when the pose is broken', () {
      final hold = LivenessSession.holdFor.inMilliseconds;
      final session = LivenessSession.start(_prompts, _start)
          .read(LivenessPrompt.turnLeft, _at(0))
          .read(null, _at(hold ~/ 2))
          .read(LivenessPrompt.turnLeft, _at(hold));
      expect(session.current, LivenessPrompt.turnLeft);
      expect(session.holdingSince, _at(hold));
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
      final ms = late.inMilliseconds - LivenessSession.holdFor.inMilliseconds;
      session = _hold(session, LivenessPrompt.turnLeft, ms);
      session = _hold(session, LivenessPrompt.lookUp, ms + late.inMilliseconds);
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
