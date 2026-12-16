import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wire/core/formatters/money.dart';
import 'package:wire/core/identity/identity_status.dart';
import 'package:wire/core/result/result.dart';
import 'package:wire/core/storage/secure_store.dart';
import 'package:wire/features/dashboard/get_account/data/account_dto.dart';
import 'package:wire/features/dashboard/get_account/data/account_repository.dart';
import 'package:wire/features/dashboard/get_account/domain/account.dart';
import 'package:wire/features/dashboard/get_account/presentation/account_view_model.dart';
import 'package:wire/features/dashboard/get_account/presentation/balance_hidden.dart';

Map<String, Object?> json({String identityStatus = 'not_started'}) => {
  'customer': {'first_name': 'Rudo', 'last_name': 'Moyo'},
  'balance': {'currency': 'USD', 'minor_units': 124050},
  'card': {'name': 'Wiremit Visa', 'last4': '4417', 'expiry': '08/29'},
  'identity_status': identityStatus,
};

final account = AccountDto.fromJson(json())
    .toDomain(updatedAt: DateTime(2026, 12, 14, 8, 12));

class StubAccountRepository implements AccountRepository {
  Result<Account> next = Ok(account);

  @override
  Future<Result<Account>> getAccount() async => next;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('mapping', () {
    test('carries the balance, card and name across', () {
      expect(account.firstName, 'Rudo');
      expect(account.balance, const Money(currency: 'USD', minorUnits: 124050));
      expect(account.card.last4, '4417');
    });

    for (final (sent, expected) in [
      ('not_started', IdentityStatus.notStarted),
      ('in_review', IdentityStatus.inReview),
      ('verified', IdentityStatus.verified),
      ('something_new', IdentityStatus.notStarted),
    ]) {
      test('identity "$sent" is $expected', () {
        final dto = AccountDto.fromJson(json(identityStatus: sent));
        expect(
          dto.toDomain(updatedAt: DateTime(2026)).identityStatus,
          expected,
        );
      });
    }
  });

  group('view model', () {
    late StubAccountRepository repository;
    late ProviderContainer container;

    setUp(() {
      repository = StubAccountRepository();
      container = ProviderContainer.test(
        overrides: [accountRepositoryProvider.overrideWithValue(repository)],
      );
    });

    AccountState state() => container.read(accountViewModelProvider);
    AccountViewModel model() =>
        container.read(accountViewModelProvider.notifier);

    test('loads, then is ready', () async {
      expect(state(), isA<AccountLoading>());
      await pumpEventQueue();
      expect(state(), isA<AccountReady>());
    });

    test('a failed first load can be retried', () async {
      repository.next = const Failed();
      state();
      await pumpEventQueue();
      expect(state(), isA<AccountFailed>());

      repository.next = Ok(account);
      final retry = model().retry();
      expect(state(), isA<AccountLoading>());
      await retry;
      expect(state(), isA<AccountReady>());
    });

    test('a failed refresh keeps the account and marks it outdated', () async {
      state();
      await pumpEventQueue();

      repository.next = const Failed();
      await model().refresh();
      final outdated = state() as AccountReady;
      expect(outdated.account, account);
      expect(outdated.outdated, isTrue);

      repository.next = Ok(account);
      await model().refresh();
      expect((state() as AccountReady).outdated, isFalse);
    });
  });

  test('the balance starts hidden, and showing it is remembered', () async {
    FlutterSecureStorage.setMockInitialValues({});
    Future<ProviderContainer> launch() async => ProviderContainer.test(
      overrides: [
        secureStoreProvider.overrideWithValue(await SecureStore.open()),
      ],
    );

    final first = await launch();
    expect(first.read(balanceHiddenProvider), isTrue);
    first.read(balanceHiddenProvider.notifier).toggle();
    await pumpEventQueue();

    final second = await launch();
    expect(second.read(balanceHiddenProvider), isFalse);
  });
}
