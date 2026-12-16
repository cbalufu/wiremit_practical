import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/attempt_limiter/attempt_access.dart';
import '../../../../core/attempt_limiter/attempt_limiter.dart';
import '../../../../core/result/result.dart';
import '../data/identity_repository.dart';
import '../domain/identity_decision.dart';
import '../domain/identity_evidence.dart';
import 'submit_identity_state.dart';

/// Sends the evidence for review and shows the decision.
class SubmitIdentityViewModel extends Notifier<SubmitIdentityState> {
  AttemptLimiter get _limiter =>
      ref.read(attemptLimiterProvider('identity').notifier);

  @override
  SubmitIdentityState build() => _blocked() ?? const SubmitReady();

  Future<void> submit(IdentityEvidence evidence) async {
    if (state is! SubmitReady) return;
    if (_blocked() case final blocked?) {
      state = blocked;
      return;
    }

    state = const SubmitSending();
    final result = await ref.read(identityRepositoryProvider).submit(evidence);
    if (!ref.mounted) return;

    switch (result) {
      case Failed():
        // No answer isn't the person's doing, so it isn't a miss.
        state = const SubmitReady(offline: true);
      case Ok(value: final IdentityRejected rejected):
        await _limiter.miss();
        if (!ref.mounted) return;
        state = switch (_limiter.check()) {
          Allowed(:final triesLeft) => SubmitDecided(
            rejected,
            triesLeft: triesLeft,
          ),
          CoolingDown(:final until) || DailyCap(:final until) => SubmitDecided(
            rejected,
            triesLeft: 0,
            retryAt: until,
          ),
        };
      case Ok(:final value):
        await _limiter.clear();
        if (!ref.mounted) return;
        state = SubmitDecided(value);
    }
  }

  /// The state to show instead of the review, if no tries are left now.
  SubmitIdentityState? _blocked() => switch (_limiter.check()) {
    Allowed() => null,
    CoolingDown(:final until) => SubmitCoolingDown(until),
    DailyCap(:final until) => SubmitDailyCap(until),
  };
}

final submitIdentityViewModelProvider =
    NotifierProvider.autoDispose<SubmitIdentityViewModel, SubmitIdentityState>(
      SubmitIdentityViewModel.new,
    );
