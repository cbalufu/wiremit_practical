import 'package:flutter_test/flutter_test.dart';
import 'package:wire/features/identity/liveness_check/domain/face_reading.dart';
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
    .read(OneFace(pose), _at(fromMs))
    .read(OneFace(pose), _at(fromMs + LivenessSession.holdFor.inMilliseconds));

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
          .read(OneFace(LivenessPrompt.turnLeft), _at(0))
          .read(OneFace(LivenessPrompt.turnLeft), _at(hold - 100));
      expect(session.current, LivenessPrompt.turnLeft);
    });

    test('starts the hold again when the pose is broken', () {
      final hold = LivenessSession.holdFor.inMilliseconds;
      final session = LivenessSession.start(_prompts, _start)
          .read(OneFace(LivenessPrompt.turnLeft), _at(0))
          .read(const OneFace(), _at(hold ~/ 2))
          .read(OneFace(LivenessPrompt.turnLeft), _at(hold));
      expect(session.current, LivenessPrompt.turnLeft);
      expect(session.holdingSince, _at(hold));
    });

    test('ignores a pose that was not asked for', () {
      final session = LivenessSession.start(
        _prompts,
        _start,
      ).read(OneFace(LivenessPrompt.turnRight), _at(500));
      expect(session.current, LivenessPrompt.turnLeft);
      expect(session.outcome, LivenessOutcome.inProgress);
    });

    test('times out when a prompt is not done in time', () {
      final session = LivenessSession.start(_prompts, _start).read(
        const OneFace(),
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
        const OneFace(),
        _start.add(LivenessSession.promptTimeout + const Duration(seconds: 1)),
      );
      expect(
        ended.read(OneFace(LivenessPrompt.turnLeft), _at(20000)).outcome,
        LivenessOutcome.timedOut,
      );
    });
    test('fails as soon as a second face is seen', () {
      final session = LivenessSession.start(
        _prompts,
        _start,
      ).read(const SeveralFaces(), _at(200));
      expect(session.outcome, LivenessOutcome.failed);
      expect(session.failure, LivenessFailure.severalFaces);
    });

    test('allows the face to leave the frame briefly', () {
      final grace = LivenessSession.faceLostGrace.inMilliseconds;
      final session = LivenessSession.start(_prompts, _start)
          .read(const NoFace(), _at(0))
          .read(const NoFace(), _at(grace))
          .read(OneFace(LivenessPrompt.turnLeft), _at(grace + 100));
      expect(session.outcome, LivenessOutcome.inProgress);
      expect(session.faceLostSince, isNull);
    });

    test('fails when the face stays out of frame too long', () {
      final grace = LivenessSession.faceLostGrace.inMilliseconds;
      final session = LivenessSession.start(
        _prompts,
        _start,
      ).read(const NoFace(), _at(0)).read(const NoFace(), _at(grace + 100));
      expect(session.outcome, LivenessOutcome.failed);
      expect(session.failure, LivenessFailure.faceLost);
    });

    test('breaks the hold when the face leaves the frame', () {
      final session = LivenessSession.start(_prompts, _start)
          .read(OneFace(LivenessPrompt.turnLeft), _at(0))
          .read(const NoFace(), _at(300));
      expect(session.holdingSince, isNull);
    });

    test('gives no failure reason for a pass or a timeout', () {
      final timedOut = LivenessSession.start(_prompts, _start).read(
        const NoFace(),
        _start.add(LivenessSession.promptTimeout + const Duration(seconds: 1)),
      );
      expect(timedOut.outcome, LivenessOutcome.timedOut);
      expect(timedOut.failure, isNull);
    });
  });
}
