import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wire/core/attempt_limiter/attempt_record.dart';
import 'package:wire/core/identity/identity_status.dart';
import 'package:wire/core/result/result.dart';
import 'package:wire/core/storage/secure_store.dart';
import 'package:wire/features/wallet/add_to_wallet/data/card_in_wallet.dart';
import 'package:wire/features/wallet/add_to_wallet/data/wallet_repository.dart';
import 'package:wire/features/wallet/add_to_wallet/domain/add_card_answer.dart';
import 'package:wire/features/wallet/add_to_wallet/presentation/add_card_state.dart';
import 'package:wire/features/wallet/add_to_wallet/presentation/add_card_view_model.dart';

import '../support.dart';

/// Answers like the fake API, without its delay. [offline] means no answer.
class _FakeWallet implements WalletRepository {
  bool offline = false;
  bool notEligible = false;
  int calls = 0;

  @override
  Future<Result<AddCardAnswer>> addCard({required String code}) async {
    calls++;
    if (offline) return const Failed();
    if (notEligible && code != '000000') {
      return const Ok(AddCardAnswer.notEligible);
    }
    return Ok(code == '000000' ? AddCardAnswer.wrongCode : AddCardAnswer.added);
  }
}

void main() {
  late _FakeWallet wallet;

  setUp(() => wallet = _FakeWallet());

  Future<ProviderContainer> container({
    Map<String, String> saved = const {},
  }) async {
    final c = ProviderContainer(
      overrides: [
        ...await appOverrides(saved: saved),
        walletRepositoryProvider.overrideWithValue(wallet),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  final verified = addCardViewModelProvider(IdentityStatus.verified);

  group('locked', () {
    for (final status in [IdentityStatus.notStarted, IdentityStatus.inReview]) {
      test('keeps the card locked when identity is ${status.name}', () async {
        final c = await container();
        final provider = addCardViewModelProvider(status);
        expect(c.read(provider), isA<AddCardLocked>());

        await c.read(provider.notifier).submit('123456');
        expect(c.read(provider), isA<AddCardLocked>());
        expect(wallet.calls, 0);
      });
    }
  });

  test('asks a verified customer for the code, with three tries', () async {
    final c = await container();
    final state = c.read(verified) as AddCardEnteringCode;
    expect(state.triesLeft, 3);
    expect(state.wrongCode, isFalse);
  });

  test('counts a wrong code and says a new one was sent', () async {
    final c = await container();
    await c.read(verified.notifier).submit('000000');

    final state = c.read(verified) as AddCardEnteringCode;
    expect(state.triesLeft, 2);
    expect(state.wrongCode, isTrue);
  });

  test('starts a 15-minute wait on the third wrong code', () async {
    final c = await container();
    for (var i = 0; i < 3; i++) {
      await c.read(verified.notifier).submit('000000');
    }

    final state = c.read(verified) as AddCardCoolingDown;
    expect(state.until, testNow.add(AttemptRecord.coolDownDuration));
  });

  test('is still waiting after a restart', () async {
    final first = await container();
    for (var i = 0; i < 3; i++) {
      await first.read(verified.notifier).submit('000000');
    }
    final saved = {
      'attempts_wallet': first
          .read(secureStoreProvider)
          .read('attempts_wallet')!,
    };

    final again = await container(saved: saved);
    expect(again.read(verified), isA<AddCardCoolingDown>());
  });

  test('adds the card with a right code and remembers it', () async {
    final c = await container();
    await c.read(verified.notifier).submit('000000');
    await c.read(verified.notifier).submit('123456');

    expect(c.read(verified), isA<AddCardAdded>());
    expect(c.read(cardInWalletProvider), isTrue);

    final again = await container(saved: {'card_in_wallet': 'true'});
    expect(again.read(verified), isA<AddCardAdded>());
  });

  test('clears the wrong codes once the card is added', () async {
    final c = await container();
    await c.read(verified.notifier).submit('000000');
    await c.read(verified.notifier).submit('123456');

    expect(
      c.read(secureStoreProvider).read('attempts_wallet'),
      contains('"misses":0'),
    );
  });

  test('does not count a try that got no answer', () async {
    final c = await container();
    wallet.offline = true;
    await c.read(verified.notifier).submit('123456');

    final state = c.read(verified) as AddCardEnteringCode;
    expect(state.triesLeft, 3);
    expect(state.offline, isTrue);
  });

  test('ends without a retry when the card is not eligible', () async {
    final c = await container();
    wallet.notEligible = true;
    await c.read(verified.notifier).submit('000000');
    await c.read(verified.notifier).submit('123456');

    expect(c.read(verified), isA<AddCardNotEligible>());
    expect(c.read(cardInWalletProvider), isFalse);
    expect(
      c.read(secureStoreProvider).read('attempts_wallet'),
      contains('"misses":0'),
    );
  });
}
