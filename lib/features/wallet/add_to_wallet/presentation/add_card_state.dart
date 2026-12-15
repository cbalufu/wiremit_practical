/// Where adding the card to the phone's wallet has got to.
sealed class AddCardState {
  const AddCardState();
}

/// Identity isn't verified, so the card can't be added.
final class AddCardLocked extends AddCardState {
  const AddCardLocked();
}

/// Waiting for the person to enter the code.
final class AddCardEnteringCode extends AddCardState {
  const AddCardEnteringCode({
    required this.triesLeft,
    this.wrongCode = false,
    this.offline = false,
  });

  final int triesLeft;

  /// The last code was wrong, and a new one has been sent.
  final bool wrongCode;

  /// The last try got no answer. It didn't count as a miss.
  final bool offline;
}

final class AddCardSending extends AddCardState {
  const AddCardSending();
}

final class AddCardAdded extends AddCardState {
  const AddCardAdded();
}

/// The card can't go in the phone's wallet. No retry: it wouldn't help.
final class AddCardNotEligible extends AddCardState {
  const AddCardNotEligible();
}

/// Too many wrong codes: try again after [until].
final class AddCardCoolingDown extends AddCardState {
  const AddCardCoolingDown(this.until);

  final DateTime until;
}

/// A second round of wrong codes: no more tries until [until].
final class AddCardDailyCap extends AddCardState {
  const AddCardDailyCap(this.until);

  final DateTime until;
}
