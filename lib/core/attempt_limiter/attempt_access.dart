/// The access decision for an attempt-limited action.
sealed class AttemptAccess {
  const AttemptAccess();
}

final class Allowed extends AttemptAccess {
  const Allowed(this.triesLeft);

  final int triesLeft;
}

final class CoolingDown extends AttemptAccess {
  const CoolingDown(this.until);

  final DateTime until;
}

final class DailyCap extends AttemptAccess {
  const DailyCap(this.until);

  final DateTime until;
}
