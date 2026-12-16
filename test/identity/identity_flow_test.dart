import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wire/features/identity/capture_document/presentation/capture_document_screen.dart';
import 'package:wire/features/identity/identity_flow.dart';
import 'package:wire/features/identity/liveness_check/data/face_detector.dart';
import 'package:wm_ui/tokens.dart';

import '../support.dart';
import 'fakes.dart';

void main() {
  setUpAll(loadPoppins);

  late int finished;
  late DateTime now;

  /// Opens the flow and goes through the document and the selfie check.
  Future<void> reachReview(WidgetTester tester) async {
    useTallPhone(tester, height: 900);
    finished = 0;
    // The simulated person follows each prompt; the clock follows the test.
    now = DateTime(2026, 12, 15, 9);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...await appOverrides(
            clock: () => now,
            openCamera: (_) async => FakeCamera(photo: tinyPng),
          ),
          faceDetectorProvider.overrideWithValue(const SimulatedFaceDetector()),
        ],
        child: MaterialApp(
          theme: WmTheme.light,
          home: IdentityFlow(onFinished: () => finished++),
        ),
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
    expect(find.text('Check and send'), findsOneWidget);
  }

  testWidgets('goes from the document and the selfie to a decision', (
    tester,
  ) async {
    await reachReview(tester);

    // Step 3: the fake review answers after its delay.
    await tester.tap(find.text('Send for review'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('You\'re verified'), findsOneWidget);

    await tester.tap(find.text('Done'));
    expect(finished, 1);
  });

  testWidgets('start again goes back to the document', (tester) async {
    await reachReview(tester);

    await tester.tap(find.text('Start again'));
    await tester.pump();
    await tester.pump();
    expect(find.byType(CaptureDocumentScreen), findsOneWidget);
  });
}
