import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wire/core/device_auth/device_auth.dart';
import 'package:wire/core/identity/identity_status.dart';
import 'package:wire/core/result/result.dart';
import 'package:wire/features/wallet/add_to_wallet/presentation/confirm_add_card_screen.dart';
import 'package:wire/features/wallet/card_details/data/card_secrets_repository.dart';
import 'package:wire/features/wallet/card_details/domain/card_secrets.dart';
import 'package:wire/features/wallet/card_details/presentation/card_details_screen.dart';
import 'package:wire/features/wallet/card_details/presentation/card_reveal.dart';
import 'package:wm_ui/components.dart';
import 'package:wm_ui/tokens.dart';

import '../support.dart';

class _FakeAuth implements DeviceAuth {
  _FakeAuth(this.result);

  final DeviceAuthResult result;
  int asked = 0;

  @override
  Future<DeviceAuthResult> confirm(String reason) async {
    asked++;
    return result;
  }
}

class _FakeSecrets implements CardSecretsRepository {
  @override
  Future<Result<CardSecrets>> getSecrets() async => const Ok(
    CardSecrets(number: '4000 1234 5678 4417', expiry: '08/29', cvv: '731'),
  );
}

void main() {
  setUpAll(loadPoppins);

  Future<List<String>> pumpScreen(
    WidgetTester tester, {
    IdentityStatus identity = IdentityStatus.verified,
    DeviceAuthResult auth = DeviceAuthResult.confirmed,
    Map<String, String> saved = const {},
  }) async {
    useTallPhone(tester, height: 1000);
    final calls = <String>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...await appOverrides(saved: saved),
          deviceAuthProvider.overrideWithValue(_FakeAuth(auth)),
          cardSecretsRepositoryProvider.overrideWithValue(_FakeSecrets()),
        ],
        child: MaterialApp(
          theme: WmTheme.light,
          home: Scaffold(
            body: CardDetailsScreen(
              name: 'Wiremit Visa',
              last4: '4417',
              identity: identity,
              onVerify: () => calls.add('verify'),
            ),
          ),
        ),
      ),
    );
    return calls;
  }

  WmWalletButton walletButton(WidgetTester tester) =>
      tester.widget(find.byType(WmWalletButton));

  group('adding to the wallet', () {
    testWidgets('is locked until identity is verified', (tester) async {
      final calls = await pumpScreen(
        tester,
        identity: IdentityStatus.notStarted,
      );

      expect(walletButton(tester).onPressed, isNull);
      expect(find.textContaining('Verify your identity'), findsOneWidget);

      await tester.tap(find.text('Verify identity'));
      expect(calls, ['verify']);
    });

    testWidgets('stays locked while identity is in review', (tester) async {
      await pumpScreen(tester, identity: IdentityStatus.inReview);

      expect(walletButton(tester).onPressed, isNull);
      expect(find.textContaining('once we\'ve checked'), findsOneWidget);
      expect(find.text('Verify identity'), findsNothing);
    });

    testWidgets('opens the confirm screen once verified', (tester) async {
      await pumpScreen(tester);
      expect(walletButton(tester).onPressed, isNotNull);

      await tester.tap(find.byType(WmWalletButton));
      await tester.pumpAndSettle();
      expect(find.byType(ConfirmAddCardScreen), findsOneWidget);
    });

    testWidgets('is not offered again once the card is added', (tester) async {
      await pumpScreen(tester, saved: {'card_in_wallet': 'true'});

      expect(find.byType(WmWalletButton), findsNothing);
      expect(find.textContaining('In Google Wallet'), findsOneWidget);
    });
  });

  group('card details', () {
    testWidgets('show after the check and hide after 30 seconds', (
      tester,
    ) async {
      await pumpScreen(tester);
      expect(find.text('4000 1234 5678 4417'), findsNothing);

      await tester.tap(find.text('Show card details'));
      await tester.pump();
      expect(find.text('4000 1234 5678 4417'), findsOneWidget);
      expect(find.text('731'), findsOneWidget);

      await tester.pump(CardReveal.showFor);
      expect(find.text('4000 1234 5678 4417'), findsNothing);
    });

    testWidgets('stay hidden when the check is cancelled', (tester) async {
      await pumpScreen(tester, auth: DeviceAuthResult.cancelled);

      await tester.tap(find.text('Show card details'));
      await tester.pump();
      expect(find.text('4000 1234 5678 4417'), findsNothing);
      expect(find.byType(WmBanner), findsNothing);
    });

    testWidgets('need a screen lock on the phone', (tester) async {
      await pumpScreen(tester, auth: DeviceAuthResult.unavailable);

      await tester.tap(find.text('Show card details'));
      await tester.pump();
      expect(find.textContaining('Set a screen lock'), findsOneWidget);
    });

    testWidgets('hide when the app is left', (tester) async {
      await pumpScreen(tester);
      await tester.tap(find.text('Show card details'));
      await tester.pump();

      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pump();
      expect(find.text('4000 1234 5678 4417'), findsNothing);
    });

    testWidgets('hide in the app switcher', (tester) async {
      await pumpScreen(tester);
      await tester.tap(find.text('Show card details'));
      await tester.pump();
      expect(find.text('4000 1234 5678 4417'), findsOneWidget);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(find.text('4000 1234 5678 4417'), findsNothing);
    });
  });
}
