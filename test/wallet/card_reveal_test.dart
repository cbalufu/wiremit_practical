import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wire/features/wallet/card_details/domain/card_secrets.dart';
import 'package:wire/features/wallet/card_details/presentation/card_reveal.dart';

const _secrets = CardSecrets(
  number: '4000 1234 5678 4417',
  expiry: '08/29',
  cvv: '123',
);

void main() {
  late ProviderContainer c;

  // Disposed inside each test: Flutter checks for pending timers before any
  // tear-down runs, and disposing must cancel the 30-second timer.
  setUp(() => c = ProviderContainer());

  // testWidgets fakes time, so the 30 seconds pass at once.
  testWidgets('starts hidden', (tester) async {
    expect(c.read(cardRevealProvider), isNull);
    c.dispose();
  });

  testWidgets('hides the details again after 30 seconds', (tester) async {
    c.read(cardRevealProvider.notifier).show(_secrets);
    expect(c.read(cardRevealProvider), same(_secrets));

    await tester.pump(CardReveal.showFor - const Duration(seconds: 1));
    expect(c.read(cardRevealProvider), isNotNull);

    await tester.pump(const Duration(seconds: 1));
    expect(c.read(cardRevealProvider), isNull);
    c.dispose();
  });

  testWidgets('starts the 30 seconds again when shown again', (tester) async {
    c.read(cardRevealProvider.notifier).show(_secrets);
    await tester.pump(const Duration(seconds: 20));
    c.read(cardRevealProvider.notifier).show(_secrets);

    await tester.pump(const Duration(seconds: 20));
    expect(c.read(cardRevealProvider), isNotNull);
    c.dispose();
  });

  testWidgets('hides at once when asked', (tester) async {
    c.read(cardRevealProvider.notifier)
      ..show(_secrets)
      ..hide();
    expect(c.read(cardRevealProvider), isNull);
    c.dispose();
  });

  testWidgets('is hidden in a new launch', (tester) async {
    c.read(cardRevealProvider.notifier).show(_secrets);
    final relaunch = ProviderContainer();
    expect(relaunch.read(cardRevealProvider), isNull);
    relaunch.dispose();
    c.dispose();
  });
}
