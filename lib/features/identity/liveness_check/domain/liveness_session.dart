import 'liveness_prompt.dart';

enum LivenessOutcome { inProgress, passed, timedOut }

/// One run through the selfie prompts.
class LivenessSession {
  LivenessSession.start(this.prompts, DateTime now)
    : step = 0,
      stepStartedAt = now,
      outcome = LivenessOutcome.inProgress;

  LivenessSession._(this.prompts, this.step, this.stepStartedAt, this.outcome);

  final List<LivenessPrompt> prompts;
  final int step;
  final DateTime stepStartedAt;
  final LivenessOutcome outcome;

  static const Duration promptTimeout = Duration(seconds: 8);

  LivenessPrompt get current => prompts[step];

  /// The detector saw [pose] at [now].
  LivenessSession read(LivenessPrompt? pose, DateTime now) {
    if (outcome != LivenessOutcome.inProgress) return this;
    if (now.difference(stepStartedAt) > promptTimeout) {
      return LivenessSession._(
        prompts,
        step,
        stepStartedAt,
        LivenessOutcome.timedOut,
      );
    }
    if (pose != current) return this;
    if (step == prompts.length - 1) {
      return LivenessSession._(
        prompts,
        step,
        stepStartedAt,
        LivenessOutcome.passed,
      );
    }
    return LivenessSession._(
      prompts,
      step + 1,
      now,
      LivenessOutcome.inProgress,
    );
  }
}
