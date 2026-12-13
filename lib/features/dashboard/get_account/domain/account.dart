import '../../../../core/formatters/money.dart';
import '../../../../core/identity/identity_status.dart';

class Account {
  const Account({
    required this.firstName,
    required this.balance,
    required this.card,
    required this.identityStatus,
    required this.updatedAt,
  });

  final String firstName;
  final Money balance;
  final AccountCard card;
  final IdentityStatus identityStatus;

  /// When the API last answered, not when the balance last changed.
  final DateTime updatedAt;
}

class AccountCard {
  const AccountCard({required this.name, required this.last4});

  final String name;
  final String last4;
}
