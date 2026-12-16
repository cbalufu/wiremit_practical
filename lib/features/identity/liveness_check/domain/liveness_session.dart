import 'face_reading.dart';
import 'liveness_prompt.dart';

enum LivenessOutcome { inProgress, passed, timedOut, failed }

/// Why a check failed, so the screen can say what to do differently.
enum LivenessFailure { faceLost, severalFaces }

/// One run through the selfie prompts.
///
/// Immutable: each reading returns the next session. Time is passed in, so
/// tests decide exactly when things happen.
class LivenessSession {
  LivenessSession.start(this.prompts, DateTime now)
    : step = 0,
      stepStartedAt = now,
      holdingSince = null,
      faceLostSince = null,
      outcome = LivenessOutcome.inProgress,
      failure = null;

  const LivenessSession._({
    required this.prompts,
    required this.step,
    required this.stepStartedAt,
    required this.holdingSince,
    required this.faceLostSince,
    required this.outcome,
    required this.failure,
  });

  final List<LivenessPrompt> prompts;
  final int step;
  final DateTime stepStartedAt;

  /// When the asked-for pose was first seen without a break, if it is held now.
  final DateTime? holdingSince;

  /// When the face left the frame, if it is out of frame now.
  final DateTime? faceLostSince;
  final LivenessOutcome outcome;

  /// Set only when [outcome] is [LivenessOutcome.failed].
  final LivenessFailure? failure;

  /// Time allowed for each prompt, counted from when it is shown.
  static const Duration promptTimeout = Duration(seconds: 8);

  /// How long a pose must be held. A flick past it doesn't count.
  static const Duration holdFor = Duration(seconds: 1);

  /// How long the face may leave the frame, such as for a turn that goes a
  /// little too far, before the check fails.
  static const Duration faceLostGrace = Duration(milliseconds: 1500);

  LivenessPrompt get current => prompts[step];

  bool get isOver => outcome != LivenessOutcome.inProgress;

  /// The detector reported [reading] at [now].
  LivenessSession read(FaceReading reading, DateTime now) {
    if (isOver) return this;
    if (now.difference(stepStartedAt) > promptTimeout) {
      return _copy(outcome: LivenessOutcome.timedOut);
    }

    switch (reading) {
      case SeveralFaces():
        return _fail(LivenessFailure.severalFaces);
      case NoFace():
        final lostSince = faceLostSince ?? now;
        if (now.difference(lostSince) > faceLostGrace) {
          return _fail(LivenessFailure.faceLost);
        }
        return _copy(holdingSince: null, faceLostSince: lostSince);
      case OneFace(:final pose):
        return _seen(pose, now);
    }
  }

  LivenessSession _seen(LivenessPrompt? pose, DateTime now) {
    if (pose != current) {
      return _copy(holdingSince: null, faceLostSince: null);
    }

    final since = holdingSince ?? now;
    if (now.difference(since) < holdFor) {
      return _copy(holdingSince: since, faceLostSince: null);
    }

    if (step == prompts.length - 1) {
      return _copy(outcome: LivenessOutcome.passed);
    }
    return LivenessSession._(
      prompts: prompts,
      step: step + 1,
      stepStartedAt: now,
      holdingSince: null,
      faceLostSince: null,
      outcome: LivenessOutcome.inProgress,
      failure: null,
    );
  }

  LivenessSession _fail(LivenessFailure why) => LivenessSession._(
    prompts: prompts,
    step: step,
    stepStartedAt: stepStartedAt,
    holdingSince: null,
    faceLostSince: faceLostSince,
    outcome: LivenessOutcome.failed,
    failure: why,
  );

  LivenessSession _copy({
    Object? holdingSince = _keep,
    Object? faceLostSince = _keep,
    LivenessOutcome? outcome,
  }) => LivenessSession._(
    prompts: prompts,
    step: step,
    stepStartedAt: stepStartedAt,
    holdingSince: identical(holdingSince, _keep)
        ? this.holdingSince
        : holdingSince as DateTime?,
    faceLostSince: identical(faceLostSince, _keep)
        ? this.faceLostSince
        : faceLostSince as DateTime?,
    outcome: outcome ?? this.outcome,
    failure: failure,
  );
}

const Object _keep = Object();
