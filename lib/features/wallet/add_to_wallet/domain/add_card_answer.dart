import '../../../../core/identity/identity_status.dart';

/// What the bank said about adding the card to the phone's wallet.
enum AddCardAnswer {
  added,
  wrongCode,

  /// The bank or the wallet won't take this card. Trying again won't help.
  notEligible,
}

/// Only a customer whose identity is verified may add the card.
bool canAddCard(IdentityStatus status) => status == IdentityStatus.verified;
