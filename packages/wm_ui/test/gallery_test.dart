import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/gallery.dart';
import 'package:wm_ui/src/gallery/samples.dart';
import 'package:wm_ui/tokens.dart';

import 'support.dart';

void main() {
  setUpAll(loadPoppins);

  for (final sample in gallerySamples) {
    for (final dark in [false, true]) {
      testWidgets('${sample.title} fits a 360-wide phone at 200% text, '
          '${dark ? 'dark' : 'light'}', (tester) async {
        // Tall enough to lay out every state at once.
        tester.view
          ..physicalSize = const Size(360, 3000)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final settings = ValueNotifier<GallerySettings?>(
          GallerySettings(dark: dark, largeText: true),
        );
        addTearDown(settings.dispose);

        await tester.pumpWidget(
          MaterialApp(
            theme: WmTheme.light,
            home: WmGalleryPage(sample: sample, settings: settings),
          ),
        );

        // An overflow anywhere fails the test by itself.
        for (final name in sample.states.keys) {
          expect(find.text(name), findsWidgets);
        }
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      });
    }
  }

  testWidgets('the chosen theme carries over to a component page', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: WmTheme.light, home: const WmGallery()),
    );
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Status chip'));
    await tester.pumpAndSettle();

    final context = tester.element(find.text('Paid'));
    expect(Theme.of(context).brightness, Brightness.dark);
  });
}
