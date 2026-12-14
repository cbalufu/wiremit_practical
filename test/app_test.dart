import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wire/app.dart';
import 'package:wm_ui/components.dart';

import 'support.dart';

void main() {
  setUpAll(loadPoppins);

  Future<void> pumpApp(
    WidgetTester tester, {
    Map<String, String> saved = const {},
  }) async {
    useTallPhone(tester, height: 1200);
    await tester.pumpWidget(
      ProviderScope(
        overrides: await appOverrides(saved: saved),
        child: const WiremitApp(),
      ),
    );
    await waitForApi(tester);
  }

  Future<void> openTab(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      ),
    );
    await tester.pumpAndSettle();
  }

  Brightness brightness(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(NavigationBar))).brightness;

  testWidgets('the component gallery opens from Profile', (tester) async {
    await pumpApp(tester);
    await openTab(tester, 'Profile');
    await tester.tap(find.text('Component gallery'));
    await tester.pumpAndSettle();

    expect(find.text('Components'), findsOneWidget);
  });

  testWidgets('a chosen theme applies at once and is saved', (tester) async {
    await pumpApp(tester);
    expect(brightness(tester), Brightness.light);

    await openTab(tester, 'Profile');
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(brightness(tester), Brightness.dark);
    expect(await const FlutterSecureStorage().read(key: 'theme_mode'), 'dark');
  });

  testWidgets('a saved theme applies at launch', (tester) async {
    await pumpApp(tester, saved: {'theme_mode': 'dark'});

    expect(brightness(tester), Brightness.dark);
  });

  testWidgets('the banner leads to verification, and the card to its tab', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();
    expect(find.text('Verify identity'), findsOneWidget);
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(WmCardTile));
    await tester.pumpAndSettle();
    expect(find.text('Your card'), findsOneWidget);
  });

  testWidgets('back returns to Home before leaving the app', (tester) async {
    await pumpApp(tester);
    await openTab(tester, 'Profile');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Rudo'), findsOneWidget);
  });

  testWidgets('at 200% text the tabs are icons that keep their names', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpApp(tester);

    for (final tab in ['Home', 'Send', 'Card', 'Profile']) {
      expect(find.bySemanticsLabel(RegExp('^$tab')), findsOneWidget);
    }
    for (final icon in [Icons.person_outline, Icons.arrow_upward]) {
      await tester.tap(find.byIcon(icon).last);
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    }
  });
}
