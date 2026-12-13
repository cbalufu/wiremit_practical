import '../../../../core/formatters/money.dart';
import '../../../../core/identity/identity_status.dart';
import '../domain/account.dart';

/// The dashboard response, as the API sends it.
class AccountDto {
  const AccountDto({
    required this.firstName,
    required this.currency,
    required this.minorUnits,
    required this.cardName,
    required this.cardLast4,
    required this.identityStatus,
  });

  factory AccountDto.fromJson(Map<String, Object?> json) {
    final customer = json['customer']! as Map<String, Object?>;
    final balance = json['balance']! as Map<String, Object?>;
    final card = json['card']! as Map<String, Object?>;
    return AccountDto(
      firstName: customer['first_name']! as String,
      currency: balance['currency']! as String,
      minorUnits: balance['minor_units']! as int,
      cardName: card['name']! as String,
      cardLast4: card['last4']! as String,
      identityStatus: json['identity_status']! as String,
    );
  }

  final String firstName;
  final String currency;
  final int minorUnits;
  final String cardName;
  final String cardLast4;
  final String identityStatus;

  Account toDomain({required DateTime updatedAt}) => Account(
    firstName: firstName,
    balance: Money(currency: currency, minorUnits: minorUnits),
    card: AccountCard(name: cardName, last4: cardLast4),
    identityStatus: switch (identityStatus) {
      'verified' => IdentityStatus.verified,
      'in_review' => IdentityStatus.inReview,
      // Anything unknown keeps the card locked.
      _ => IdentityStatus.notStarted,
    },
    updatedAt: updatedAt,
  );
}
