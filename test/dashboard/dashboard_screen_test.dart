import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wire/core/fake_api/fake_api.dart';
import 'package:wire/features/dashboard/dashboard_screen.dart';
import 'package:wm_ui/components.dart';
import 'package:wm_ui/tokens.dart';

import '../support.dart';

void main() {
  setUpAll(loadPoppins);

  Future<void> pumpDashboard(
    WidgetTester tester, {
    FakeApiMode mode = FakeApiMode.normal,
    ThemeData? theme,
    double textScale = 1,
    Map<String, String> saved = const {},
  }) async {
    useTallPhone(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: await appOverrides(saved: saved),
        child: MaterialApp(
          theme: theme ?? WmTheme.light,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: Scaffold(
            body: DashboardScreen(
              onVerify: () {},
              onOpenCard: () {},
              onSend: () {},
            ),
          ),
        ),
      ),
    );
    setApiMode(tester, DashboardScreen, mode);
  }

  testWidgets('shows placeholders, then the account', (tester) async {
    await pumpDashboard(tester, saved: {'balance_hidden': 'false'});
    expect(find.byType(WmSkeleton), findsWidgets);

    await waitForApi(tester);
    expect(find.byType(WmSkeleton), findsNothing);
    expect(find.text('Good morning'), findsOneWidget);
    expect(find.text('Rudo'), findsOneWidget);
    expect(find.text('USD 1,240.50'), findsOneWidget);
    expect(find.text('Updated 08:37'), findsOneWidget);
    expect(find.text('Locked'), findsOneWidget);
    expect(find.text('Today, 08:12'), findsOneWidget);
    expect(find.byType(WmListRow), findsNWidgets(5));
  });

  testWidgets('recovers from a failed load', (tester) async {
    await pumpDashboard(
      tester,
      mode: FakeApiMode.offline,
      saved: {'balance_hidden': 'false'},
    );
    await waitForApi(tester);
    expect(find.text('We couldn\'t load your account'), findsOneWidget);
    expect(find.text('USD 1,240.50'), findsNothing);
    expect(find.text('Try again'), findsOneWidget);

    setApiMode(tester, DashboardScreen, FakeApiMode.normal);
    await tester.tap(find.text('Try again'));
    await waitForApi(tester);
    expect(find.text('USD 1,240.50'), findsOneWidget);
    expect(find.text('Tariro M.'), findsOneWidget);
  });

  testWidgets('a refresh that fails keeps the account and says it is old', (
    tester,
  ) async {
    await pumpDashboard(tester, saved: {'balance_hidden': 'false'});
    await waitForApi(tester);

    setApiMode(tester, DashboardScreen, FakeApiMode.offline);
    await tester.fling(find.text('Rudo'), const Offset(0, 1200), 2000);
    await tester.pumpAndSettle();

    expect(find.textContaining('as it was at 08:37'), findsOneWidget);
    expect(find.text('USD 1,240.50'), findsOneWidget);
    expect(find.text('Tariro M.'), findsOneWidget);
  });

  testWidgets('invites a first send when there is no activity', (tester) async {
    await pumpDashboard(tester, mode: FakeApiMode.noActivity);
    await waitForApi(tester);

    expect(find.text('No activity yet'), findsOneWidget);
    expect(find.text('See all'), findsNothing);
  });

  testWidgets('the balance is hidden at first launch until asked for', (
    tester,
  ) async {
    await pumpDashboard(tester);
    await waitForApi(tester);
    expect(find.text('USD 1,240.50'), findsNothing);

    await tester.tap(find.byTooltip('Show amount'));
    await tester.pump();
    expect(find.text('USD 1,240.50'), findsOneWidget);
  });

  testWidgets('the activity list scrolls through every page', (tester) async {
    await pumpDashboard(tester);
    await waitForApi(tester);
    await tester.tap(find.text('See all'));
    await tester.pumpAndSettle();

    final list = find.byType(Scrollable).last;
    final end = find.text('That\'s all your activity');
    for (var i = 0; i < 200 && end.evaluate().isEmpty; i++) {
      await tester.drag(list, const Offset(0, -2000));
      await waitForApi(tester);
    }
    expect(end, findsOneWidget);
  });

  for (final (name, theme) in [
    ('light', WmTheme.light),
    ('dark', WmTheme.dark),
  ]) {
    for (final mode in FakeApiMode.values) {
      testWidgets('fits a 360-wide phone at 200% text: $name, ${mode.name}', (
        tester,
      ) async {
        await pumpDashboard(tester, mode: mode, theme: theme, textScale: 2);
        await waitForApi(tester);

        expect(find.byType(WmSkeleton), findsNothing);
        // An overflow anywhere fails the test by itself.
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      });
    }
  }
}
