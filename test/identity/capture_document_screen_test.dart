import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wire/core/camera/camera_permission.dart';
import 'package:wire/core/camera/camera_source.dart';
import 'package:wire/features/identity/capture_document/data/document_picker.dart';
import 'package:wire/features/identity/capture_document/domain/document.dart';
import 'package:wire/features/identity/capture_document/presentation/capture_document_screen.dart';
import 'package:wm_ui/tokens.dart';

import '../support.dart';
import 'fakes.dart';

void main() {
  setUpAll(loadPoppins);

  Future<List<CapturedDocument>> pumpScreen(
    WidgetTester tester, {
    FakeCameraPermission? permission,
    PickDocument? pick,
    ThemeData? theme,
    double height = 740,
  }) async {
    useTallPhone(tester, height: height);
    final done = <CapturedDocument>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cameraPermissionProvider.overrideWithValue(
            permission ?? FakeCameraPermission(CameraAccess.granted),
          ),
          openCameraProvider.overrideWithValue(
            (_) async => FakeCamera(photo: tinyPng),
          ),
          pickDocumentProvider.overrideWithValue(pick ?? () async => null),
        ],
        child: MaterialApp(
          theme: theme ?? WmTheme.light,
          home: CaptureDocumentScreen(onDone: done.add),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    return done;
  }

  Future<void> findAllCorners(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pump();
  }

  testWidgets('photograph, retake, then use the photo', (tester) async {
    final done = await pumpScreen(tester);
    await findAllCorners(tester);
    expect(find.textContaining('All 4 corners found'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Take photo'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Is this photo clear?'), findsOneWidget);

    await tester.tap(find.text('Retake'));
    await tester.pump();
    await findAllCorners(tester);
    await tester.tap(find.bySemanticsLabel('Take photo'));
    await tester.pump();
    await tester.pump();
    await tester.tap(find.text('Use this photo'));
    expect(done.single.type, DocumentType.passport);
  });

  testWidgets('explains the camera first, and takes no for an answer', (
    tester,
  ) async {
    final permission = FakeCameraPermission(CameraAccess.denied);
    await pumpScreen(tester, permission: permission);
    expect(find.text('Use your camera'), findsOneWidget);

    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(permission.timesAsked, 0);
    expect(find.text('Your camera is off'), findsOneWidget);
    expect(find.text('Upload a file'), findsOneWidget);
  });

  testWidgets('a final no offers the phone\'s settings', (tester) async {
    final permission = FakeCameraPermission(
      CameraAccess.denied,
      afterAsking: CameraAccess.blocked,
    );
    await pumpScreen(tester, permission: permission);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open settings'));
    expect(permission.openedSettings, isTrue);
  });

  testWidgets('choosing again goes back to the files', (tester) async {
    var timesOpened = 0;
    await pumpScreen(
      tester,
      pick: () async {
        timesOpened++;
        return (name: 'my-id.png', bytes: tinyPng);
      },
    );
    await tester.tap(find.text('Upload a file'));
    await tester.pump();
    await findAllCorners(tester);
    expect(find.text('my-id.png'), findsOneWidget);

    await tester.tap(find.text('Choose again'));
    await tester.pump();
    await findAllCorners(tester);
    expect(timesOpened, 2);
    expect(find.text('Use this file'), findsOneWidget);
  });

  testWidgets('a file that cannot be used is explained', (tester) async {
    await pumpScreen(tester, pick: () async => throw const UnreadableFile());
    await tester.tap(find.text('Upload a file'));
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('couldn\'t open that file'), findsOneWidget);
    await findAllCorners(tester);
  });

  for (final (name, theme) in [
    ('light', WmTheme.light),
    ('dark', WmTheme.dark),
  ]) {
    testWidgets('fits a 360-wide phone at 200% text: $name', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      // The sheet, the camera-off panel, then the camera and the photo.
      await pumpScreen(
        tester,
        theme: theme,
        permission: FakeCameraPermission(CameraAccess.denied),
      );
      await tester.ensureVisible(find.text('Not now'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());

      await pumpScreen(tester, theme: theme, height: 2400);
      await findAllCorners(tester);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await tester.tap(find.bySemanticsLabel('Take photo'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Use this photo'), findsOneWidget);
    });
  }
}
