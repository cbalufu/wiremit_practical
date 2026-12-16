import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wire/core/debug/selfie_check_mode.dart';
import 'package:wire/features/identity/liveness_check/data/face_detector.dart';
import 'package:wire/features/identity/liveness_check/domain/face_reading.dart';
import 'package:wire/features/identity/liveness_check/domain/liveness_prompt.dart';
import 'package:wire/features/identity/liveness_check/domain/liveness_session.dart';

const _tick = Duration(milliseconds: 1);

/// Runs a whole check against the simulated detector, stepping the session's
/// clock by the detector's usual 250 ms per reading.
Future<LivenessSession> _runCheck(SimulatedSelfie behaviour) async {
  final start = DateTime(2026, 12, 15, 9);
  var now = start;
  var session = LivenessSession.start(const [
    LivenessPrompt.turnLeft,
    LivenessPrompt.turnRight,
    LivenessPrompt.lookUp,
    LivenessPrompt.smile,
  ], start);

  final detector = SimulatedFaceDetector(behaviour: behaviour, tick: _tick);
  await for (final reading in detector.watch(() => session.current)) {
    now = now.add(const Duration(milliseconds: 250));
    session = session.read(reading, now);
    if (session.isOver) break;
  }
  return session;
}

void main() {
  test('looks ahead first, then does the pose asked for', () async {
    final readings = await const SimulatedFaceDetector(tick: _tick)
        .watch(() => LivenessPrompt.blink)
        .take(5)
        .toList();

    expect(readings.take(3).map((r) => (r as OneFace).pose), [
      null,
      null,
      null,
    ]);
    expect(
      readings.skip(3).map((r) => (r as OneFace).pose),
      everyElement(LivenessPrompt.blink),
    );
  });

  test('a person who follows the prompts passes', () async {
    final session = await _runCheck(SimulatedSelfie.follows);
    expect(session.outcome, LivenessOutcome.passed);
  });

  test('a person who stays still times out', () async {
    final session = await _runCheck(SimulatedSelfie.staysStill);
    expect(session.outcome, LivenessOutcome.timedOut);
    expect(session.step, 0);
  });

  test('a second face fails the check on the second prompt', () async {
    final session = await _runCheck(SimulatedSelfie.secondFace);
    expect(session.outcome, LivenessOutcome.failed);
    expect(session.failure, LivenessFailure.severalFaces);
    expect(session.step, 1);
  });

  test('the second face never shows during the first prompt', () async {
    final readings = await const SimulatedFaceDetector(
      behaviour: SimulatedSelfie.secondFace,
      tick: _tick,
    ).watch(() => LivenessPrompt.turnLeft).take(20).toList();

    expect(readings, everyElement(isA<OneFace>()));
  });

  test('the debug switch picks how the simulated person behaves', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    SimulatedSelfie behaviour() => (container.read(
      faceDetectorProvider,
    ) as SimulatedFaceDetector).behaviour;

    expect(behaviour(), SimulatedSelfie.follows);
    container
        .read(selfieCheckModeProvider.notifier)
        .select(SelfieCheckMode.timesOut);
    expect(behaviour(), SimulatedSelfie.staysStill);
    container
        .read(selfieCheckModeProvider.notifier)
        .select(SelfieCheckMode.secondFace);
    expect(behaviour(), SimulatedSelfie.secondFace);
  });
}
