import 'liveness_prompt.dart';

enum LivenessOutcome { inProgress, passed, timedOut }

/// One run through the selfie prompts.
///
/// Immutable: each reading returns the next session. Time is passed in, so
/// tests decide exactly when things happen.
class LivenessSession {
  LivenessSession.start(this.prompts, DateTime now)
    : step = 0,
      stepStartedAt = now,
      holdingSince = null,
      outcome = LivenessOutcome.inProgress;

  const LivenessSession._({
    required this.prompts,
    required this.step,
    required this.stepStartedAt,
    required this.holdingSince,
    required this.outcome,
  });

  final List<LivenessPrompt> prompts;
  final int step;
  final DateTime stepStartedAt;

  /// When the asked-for pose was first seen without a break, if it is held now.
  final DateTime? holdingSince;
  final LivenessOutcome outcome;

  /// Time allowed for each prompt, counted from when it is shown.
  static const Duration promptTimeout = Duration(seconds: 8);

  /// How long a pose must be held. A flick past it doesn't count.
  static const Duration holdFor = Duration(seconds: 1);

  LivenessPrompt get current => prompts[step];

  bool get isOver => outcome != LivenessOutcome.inProgress;

  /// The detector saw [pose] at [now]; null means looking straight ahead.
  LivenessSession read(LivenessPrompt? pose, DateTime now) {
    if (isOver) return this;
    if (now.difference(stepStartedAt) > promptTimeout) {
      return _copy(outcome: LivenessOutcome.timedOut);
    }
    if (pose != current) return _copy(holdingSince: null);

    final since = holdingSince ?? now;
    if (now.difference(since) < holdFor) return _copy(holdingSince: since);

    if (step == prompts.length - 1) {
      return _copy(outcome: LivenessOutcome.passed);
    }
    return LivenessSession._(
      prompts: prompts,
      step: step + 1,
      stepStartedAt: now,
      holdingSince: null,
      outcome: LivenessOutcome.inProgress,
    );
  }

  LivenessSession _copy({
    Object? holdingSince = _keep,
    LivenessOutcome? outcome,
  }) => LivenessSession._(
    prompts: prompts,
    step: step,
    stepStartedAt: stepStartedAt,
    holdingSince: identical(holdingSince, _keep)
        ? this.holdingSince
        : holdingSince as DateTime?,
    outcome: outcome ?? this.outcome,
  );
}

const Object _keep = Object();
