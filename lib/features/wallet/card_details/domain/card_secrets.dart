/// The card details hidden behind a fingerprint or face check. Sample values
/// only: never a real card.
class CardSecrets {
  const CardSecrets({
    required this.number,
    required this.expiry,
    required this.cvv,
  });

  /// Grouped in fours, as printed on the card.
  final String number;

  /// MM/YY.
  final String expiry;
  final String cvv;
}
