import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/components.dart';
import 'package:wm_ui/tokens.dart';

import 'support.dart';

/// Four components that between them show the palette, type scale and shapes.
///
/// Make the images on Linux, where CI checks them: text renders differently on
/// other systems. After a deliberate design change, run
/// `flutter test --update-goldens test/golden_test.dart` and look at the result.
void main() {
  setUpAll(() async {
    await loadPoppins();
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
  });

  for (final (name, theme) in [
    ('light', WmTheme.light),
    ('dark', WmTheme.dark),
  ]) {
    testWidgets('the design language looks right in $name', (tester) async {
      tester.view
        ..physicalSize = const Size(720, 860)
        ..devicePixelRatio = 2;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: theme,
          home: const _Sheet(),
        ),
      );

      await expectLater(
        find.byType(_Sheet),
        matchesGoldenFile('goldens/design_language_$name.png'),
      );
    });
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Padding(
      padding: const EdgeInsets.all(WmSpace.screen),
      child: Column(
        spacing: WmSpace.lg,
        children: [
          WmAmountDisplay(
            label: 'Available balance',
            currency: 'USD',
            amount: '1,240.50',
            onToggleHidden: () {},
          ),
          WmBanner(
            icon: Icons.lock_outline,
            message: 'Verify your identity to unlock your card',
            actionLabel: 'Verify',
            onAction: () {},
          ),
          WmCardTile(
            name: 'Wiremit Visa',
            last4: '4417',
            status: const WmStatusChip.active(),
            onTap: () {},
          ),
          WmButton(label: 'Continue', onPressed: () {}),
        ],
      ),
    ),
  );
}
