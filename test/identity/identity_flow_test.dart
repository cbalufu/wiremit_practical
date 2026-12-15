import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wire/features/identity/identity_flow.dart';
import 'package:wire/features/identity/liveness_check/data/face_detector.dart';
import 'package:wm_ui/tokens.dart';

import '../support.dart';
import 'fakes.dart';

void main() {
  setUpAll(loadPoppins);

  testWidgets('goes from the document to the selfie check to the review', (
    tester,
  ) async {
    useTallPhone(tester, height: 900);
    // The simulated person follows each prompt; the clock follows the test.
    var now = DateTime(2026, 12, 15, 9);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...await appOverrides(
            clock: () => now,
            openCamera: (_) async => FakeCamera(photo: tinyPng),
          ),
          faceDetectorProvider.overrideWithValue(const SimulatedFaceDetector()),
        ],
        child: MaterialApp(theme: WmTheme.light, home: const IdentityFlow()),
      ),
    );

    // Step 1: all four corners, then the photo.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 2500));
    await tester.tap(find.bySemanticsLabel('Take photo'));
    await tester.pump();
    await tester.pump();
    await tester.tap(find.text('Use this photo'));
    await tester.pump();
    await tester.pump();
    await tester.tap(find.text('Start'));
    await tester.pump();
    expect(find.text('Step 1 of 4'), findsOneWidget);

    // Step 2: let the simulated person do every pose.
    for (var i = 0; i < 40 && find.text('Continue').evaluate().isEmpty; i++) {
      now = now.add(const Duration(milliseconds: 250));
      await tester.pump(const Duration(milliseconds: 250));
    }
    await tester.tap(find.text('Continue'));
    await tester.pump();

    expect(find.text('Review'), findsOneWidget);
  });
}
