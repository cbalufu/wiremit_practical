import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wire/core/fake_api/fake_api.dart';
import 'package:wire/core/identity/identity_status.dart';
import 'package:wire/core/result/result.dart';
import 'package:wire/features/wallet/add_to_wallet/data/wallet_repository.dart';
import 'package:wire/features/wallet/add_to_wallet/domain/add_card_answer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  ApiWalletRepository repository([FakeApiMode mode = FakeApiMode.normal]) =>
      ApiWalletRepository(
        FakeApi(
          bundle: rootBundle,
          now: DateTime.now,
          mode: () => mode,
          delay: Duration.zero,
        ),
      );

  group('canAddCard', () {
    test('lets only a verified customer add the card', () {
      expect(canAddCard(IdentityStatus.verified), isTrue);
      expect(canAddCard(IdentityStatus.inReview), isFalse);
      expect(canAddCard(IdentityStatus.notStarted), isFalse);
    });
  });

  group('addCard', () {
    test('adds the card for any code but 000000', () async {
      final result = await repository().addCard(code: '123456');
      expect(result, isA<Ok<AddCardAnswer>>());
      expect((result as Ok<AddCardAnswer>).value, AddCardAnswer.added);
    });

    test('refuses 000000 as a wrong code', () async {
      final result = await repository().addCard(code: '000000');
      expect((result as Ok<AddCardAnswer>).value, AddCardAnswer.wrongCode);
    });

    test('fails without an answer when offline', () async {
      final result = await repository(FakeApiMode.offline)
          .addCard(code: '123456');
      expect(result, isA<Failed<AddCardAnswer>>());
    });
  });
}
