import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/components.dart';

import 'support.dart';

void main() {
  setUpAll(loadPoppins);

  testWidgets('a loading button ignores taps', (tester) async {
    var taps = 0;
    await pumpComponent(
      tester,
      WmButton(label: 'Submit', loading: true, onPressed: () => taps++),
    );
    await tester.tap(find.byType(WmButton));

    expect(taps, 0);
  });

  testWidgets('a hidden amount is not on screen or read aloud', (tester) async {
    await pumpComponent(
      tester,
      const WmAmountDisplay(
        currency: 'USD',
        amount: '1,240.50',
        label: 'Available balance',
        hidden: true,
      ),
    );

    expect(find.textContaining('1,240.50'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('1,240.50')), findsNothing);
    expect(find.bySemanticsLabel('Available balance, Hidden'), findsOneWidget);
  });

  testWidgets('the code input keeps only digits and completes at six', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final completed = <String>[];
    await pumpComponent(
      tester,
      WmCodeInput(controller: controller, onCompleted: completed.add),
    );

    await tester.enterText(find.byType(TextField), '42a8');
    expect(controller.text, '428');
    expect(completed, isEmpty);

    await tester.enterText(find.byType(TextField), '4281 9377');
    expect(completed, ['428193']);
  });

  testWidgets('a locked wallet button stays visible and says it is locked', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      const WmWalletButton(wallet: WmWallet.apple, onPressed: null),
    );

    expect(find.text('Add to Apple Wallet'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
  });

  testWidgets('skeletons stay still with reduced motion on', (tester) async {
    await pumpComponent(tester, const WmSkeleton(), reduceMotion: true);

    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('the camera frame names the missing corner', (tester) async {
    await pumpComponent(
      tester,
      const WmCameraFrame(
        found: {WmCorner.topLeft, WmCorner.topRight, WmCorner.bottomRight},
        child: SizedBox(),
      ),
    );

    expect(
      find.bySemanticsLabel('Camera. Missing bottom-left corner'),
      findsOneWidget,
    );
  });

  testWidgets('segments stack at 200% text instead of splitting words', (
    tester,
  ) async {
    Future<void> pumpAt(double scale) => pumpComponent(
      tester,
      MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: SizedBox(
          width: 320,
          child: WmSegmentedControl(
            options: const {0: 'Passport', 1: 'National ID', 2: 'Licence'},
            selected: 0,
            onChanged: (_) {},
          ),
        ),
      ),
    );
    double top(String label) => tester.getTopLeft(find.text(label)).dy;

    await pumpAt(1);
    expect(top('National ID'), top('Passport'));

    await pumpAt(2);
    expect(top('National ID'), greaterThan(top('Passport')));
  });
}
