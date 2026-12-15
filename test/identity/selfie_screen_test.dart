import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wire/core/camera/camera_permission.dart';
import 'package:wire/features/identity/liveness_check/data/face_detector.dart';
import 'package:wire/features/identity/liveness_check/domain/face_reading.dart';
import 'package:wire/features/identity/liveness_check/domain/liveness_prompt.dart';
import 'package:wire/features/identity/liveness_check/domain/liveness_session.dart';
import 'package:wire/features/identity/liveness_check/presentation/liveness_wording.dart';
import 'package:wire/features/identity/liveness_check/presentation/selfie_screen.dart';
import 'package:wm_ui/tokens.dart';

import '../support.dart';
import 'fakes.dart';

class _ManualDetector implements FaceDetector {
  final _readings = StreamController<FaceReading>.broadcast();
  late LivenessPrompt Function() asking;

  @override
  Stream<FaceReading> watch(LivenessPrompt Function() asking) {
    this.asking = asking;
    return _readings.stream;
  }
}

void main() {
  setUpAll(loadPoppins);

  late _ManualDetector detector;
  late DateTime now;
  late FakeCameraPermission permission;
  Uint8List? done;

  setUp(() {
    detector = _ManualDetector();
    now = DateTime(2026, 12, 15, 9);
    permission = FakeCameraPermission(CameraAccess.granted);
    done = null;
  });

  Future<void> tapStart(WidgetTester tester) async {
    await tester.tap(find.text('Start'));
    await tester.pump();
  }

  /// Opens the screen and, unless [start] is false, starts the prompts.
  Future<void> pumpScreen(WidgetTester tester, {bool start = true}) async {
    useTallPhone(tester, height: 900);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...await appOverrides(
            clock: () => now,
            cameraPermission: permission,
            openCamera: (_) async => FakeCamera(photo: tinyPng),
          ),
          faceDetectorProvider.overrideWithValue(detector),
        ],
        child: MaterialApp(
          theme: WmTheme.light,
          home: SelfieScreen(onDone: (photo) => done = photo),
        ),
      ),
    );
    await tester.pump();
    if (start) await tapStart(tester);
  }

  Future<void> send(WidgetTester tester, FaceReading reading) async {
    detector._readings.add(reading);
    // One pump delivers the reading, the next shows what it changed.
    await tester.pump();
    await tester.pump();
  }

  Future<void> doPose(WidgetTester tester) async {
    final prompt = detector.asking();
    await send(tester, OneFace(prompt));
    now = now.add(LivenessSession.holdFor);
    await send(tester, OneFace(prompt));
  }

  Future<void> runOutOfTime(WidgetTester tester) async {
    now = now.add(LivenessSession.promptTimeout + const Duration(seconds: 1));
    await send(tester, const OneFace());
  }

  testWidgets('gets the person ready before the first prompt', (tester) async {
    await pumpScreen(tester, start: false);

    expect(find.text('Get ready'), findsOneWidget);
    expect(find.text('Find good light'), findsOneWidget);
    await tapStart(tester);
    expect(find.text('Step 1 of 4'), findsOneWidget);
  });

  testWidgets('shows the first prompt and where it is in the check', (
    tester,
  ) async {
    await pumpScreen(tester);

    expect(find.text('Step 1 of 4'), findsOneWidget);
    expect(find.text(detector.asking().instruction), findsOneWidget);
  });

  testWidgets('says to hold still once the pose is seen', (tester) async {
    await pumpScreen(tester);
    expect(find.text('That\'s it, hold still'), findsNothing);

    await send(tester, OneFace(detector.asking()));
    expect(find.text('That\'s it, hold still'), findsOneWidget);

    await send(tester, const OneFace());
    expect(find.text('That\'s it, hold still'), findsNothing);
  });

  testWidgets('moves to the next prompt once a pose is held', (tester) async {
    await pumpScreen(tester);
    await doPose(tester);

    expect(find.text('Step 2 of 4'), findsOneWidget);
    expect(find.text(detector.asking().instruction), findsOneWidget);
  });

  testWidgets('shows the selfie after a pass and hands it on', (tester) async {
    await pumpScreen(tester);
    for (var i = 0; i < 4; i++) {
      await doPose(tester);
    }
    await tester.pump();

    expect(find.bySemanticsLabel('Your selfie'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    expect(done, tinyPng);
  });

  testWidgets('says time ran out, with the tries left', (tester) async {
    await pumpScreen(tester);
    await runOutOfTime(tester);
    await tester.pump();

    expect(find.text('Time ran out'), findsOneWidget);
    expect(find.textContaining('You have 2 tries left.'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Get ready'), findsOneWidget);
    await tapStart(tester);
    expect(find.text('Step 1 of 4'), findsOneWidget);
  });

  testWidgets('says why a second face failed the check', (tester) async {
    await pumpScreen(tester);
    await send(tester, const SeveralFaces());
    await tester.pump();

    expect(find.text('Only you should be in the picture'), findsOneWidget);
  });

  testWidgets('says when to come back after three misses', (tester) async {
    await pumpScreen(tester);
    for (var i = 0; i < 3; i++) {
      await runOutOfTime(tester);
      await tester.pump();
      if (i < 2) {
        await tester.tap(find.text('Try again'));
        await tester.pump();
        await tester.pump();
        await tapStart(tester);
      }
    }

    expect(find.text('Too many tries'), findsOneWidget);
  });

  testWidgets('explains the camera before the phone asks', (tester) async {
    permission = FakeCameraPermission(
      CameraAccess.denied,
      afterAsking: CameraAccess.granted,
    );
    await pumpScreen(tester, start: false);
    await tester.pumpAndSettle();

    expect(find.text('Use your camera'), findsOneWidget);
    expect(permission.timesAsked, 0);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(permission.timesAsked, 1);
    expect(find.text('Get ready'), findsOneWidget);
  });
}
