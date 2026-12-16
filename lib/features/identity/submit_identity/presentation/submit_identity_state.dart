import '../domain/identity_decision.dart';

sealed class SubmitIdentityState {
  const SubmitIdentityState();
}

/// Showing what will be sent, before the person sends it.
final class SubmitReady extends SubmitIdentityState {
  const SubmitReady({this.offline = false});

  /// The last try got no answer. Nothing was counted.
  final bool offline;
}

final class SubmitSending extends SubmitIdentityState {
  const SubmitSending();
}

final class SubmitDecided extends SubmitIdentityState {
  const SubmitDecided(this.decision, {this.triesLeft, this.retryAt});

  final IdentityDecision decision;

  /// After a rejection, how many tries remain before a wait.
  final int? triesLeft;

  /// After a rejection that used the last try, when the next one is allowed.
  final DateTime? retryAt;
}

final class SubmitCoolingDown extends SubmitIdentityState {
  const SubmitCoolingDown(this.until);

  final DateTime until;
}

final class SubmitDailyCap extends SubmitIdentityState {
  const SubmitDailyCap(this.until);

  final DateTime until;
}
