/// An exact amount, held in minor units (cents) so it never rounds.
class Money {
  const Money({required this.currency, required this.minorUnits});

  final String currency;
  final int minorUnits;

  /// Without the currency: "1,240.50".
  String get amount {
    final units = minorUnits.abs();
    final whole = (units ~/ 100).toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+$)'),
      (_) => ',',
    );
    final cents = (units % 100).toString().padLeft(2, '0');
    return '${minorUnits < 0 ? '-' : ''}$whole.$cents';
  }

  /// With the currency: "USD 1,240.50".
  @override
  String toString() => '$currency $amount';

  @override
  bool operator ==(Object other) =>
      other is Money &&
      other.currency == currency &&
      other.minorUnits == minorUnits;

  @override
  int get hashCode => Object.hash(currency, minorUnits);
}
