import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wire/core/identity/identity_status.dart';
import 'package:wire/core/result/result.dart';
import 'package:wire/features/wallet/add_to_wallet/data/wallet_repository.dart';
import 'package:wire/features/wallet/add_to_wallet/domain/add_card_answer.dart';
import 'package:wire/features/wallet/add_to_wallet/presentation/confirm_add_card_screen.dart';
import 'package:wire/features/wallet/add_to_wallet/presentation/resend_code.dart';
import 'package:wm_ui/components.dart';
import 'package:wm_ui/tokens.dart';

import '../support.dart';

class _FakeWallet implements WalletRepository {
  _FakeWallet({this.notEligible = false});

  final bool notEligible;

  @override
  Future<Result<AddCardAnswer>> addCard({required String code}) async =>
      Ok(switch (code) {
        '000000' => AddCardAnswer.wrongCode,
        _ when notEligible => AddCardAnswer.notEligible,
        _ => AddCardAnswer.added,
      });
}

void main() {
  setUpAll(loadPoppins);

  Future<void> pumpScreen(
    WidgetTester tester, {
    IdentityStatus identity = IdentityStatus.verified,
    bool notEligible = false,
  }) async {
    useTallPhone(tester, height: 900);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...await appOverrides(),
          walletRepositoryProvider.overrideWithValue(
            _FakeWallet(notEligible: notEligible),
          ),
        ],
        child: MaterialApp(
          theme: WmTheme.light,
          home: ConfirmAddCardScreen(
            identity: identity,
            wallet: WmWallet.google,
            onDone: () {},
          ),
        ),
      ),
    );
  }

  Future<void> enter(WidgetTester tester, String code) async {
    await tester.enterText(find.byType(EditableText), code);
    await tester.pump();
    await tester.tap(find.text('Add card'));
    await tester.pumpAndSettle();
  }

  Future<void> agree(WidgetTester tester) async {
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
  }

  testWidgets('needs the terms agreed and six digits', (tester) async {
    await pumpScreen(tester);
    WmButton button() =>
        tester.widget(find.widgetWithText(WmButton, 'Add card'));

    expect(button().onPressed, isNull);
    await tester.enterText(find.byType(EditableText), '123456');
    await tester.pump();
    expect(button().onPressed, isNull);

    await agree(tester);
    expect(button().onPressed, isNotNull);
  });

  testWidgets('a wrong code says a new one was sent, with tries left', (
    tester,
  ) async {
    await pumpScreen(tester);
    await agree(tester);
    await enter(tester, '000000');

    expect(find.textContaining('We\'ve sent you a new one'), findsOneWidget);
    expect(find.textContaining('2 tries left'), findsOneWidget);
  });

  testWidgets('the third wrong code starts the wait', (tester) async {
    await pumpScreen(tester);
    await agree(tester);
    for (var i = 0; i < 3; i++) {
      await enter(tester, '000000');
    }

    expect(find.text('Too many incorrect codes'), findsOneWidget);
    expect(find.textContaining('try again at'), findsOneWidget);
  });

  testWidgets('a right code adds the card', (tester) async {
    await pumpScreen(tester);
    await agree(tester);
    await enter(tester, '482913');

    expect(find.text('Card added'), findsOneWidget);
    expect(find.textContaining('Google Wallet'), findsWidgets);
  });

  testWidgets('an unverified customer never sees the code form', (
    tester,
  ) async {
    await pumpScreen(tester, identity: IdentityStatus.notStarted);

    expect(find.text('Verify your identity first'), findsOneWidget);
    expect(find.byType(EditableText), findsNothing);
  });

  testWidgets('a card the wallet won\'t take gets no retry', (tester) async {
    await pumpScreen(tester, notEligible: true);
    await agree(tester);
    await enter(tester, '482913');

    expect(find.text('This card can\'t be added'), findsOneWidget);
    expect(find.byType(EditableText), findsNothing);
    expect(find.text('Back to card'), findsOneWidget);
  });

  testWidgets('a new code can be asked for after 30 seconds', (tester) async {
    await pumpScreen(tester);
    expect(find.text('Resend code in 0:30'), findsOneWidget);

    await tester.pump(ResendCode.wait);
    await tester.tap(find.text('Resend code'));
    await tester.pump();
    expect(find.text('We\'ve sent you a new code.'), findsOneWidget);
    expect(find.text('Resend code in 0:30'), findsOneWidget);
  });

  testWidgets('a wrong code starts the resend wait again', (tester) async {
    await pumpScreen(tester);
    await agree(tester);
    await tester.pump(const Duration(seconds: 20));
    await enter(tester, '000000');

    expect(find.text('Resend code in 0:30'), findsOneWidget);
  });
}
