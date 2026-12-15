import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wire/core/camera/camera_off_reason.dart';
import 'package:wire/core/camera/camera_permission.dart';
import 'package:wire/core/camera/camera_source.dart';
import 'package:wire/core/debug/identity_check_mode.dart';
import 'package:wire/features/identity/capture_document/data/document_picker.dart';
import 'package:wire/features/identity/capture_document/domain/document.dart';
import 'package:wire/features/identity/capture_document/domain/document_file_check.dart';
import 'package:wire/features/identity/capture_document/presentation/capture_document_state.dart';
import 'package:wire/features/identity/capture_document/presentation/capture_document_view_model.dart';
import 'package:wm_ui/components.dart';

import 'fakes.dart';

/// Long enough for the mocked scan to look at all four corners.
const _scanTime = Duration(milliseconds: 2500);

void main() {
  late FakeCameraPermission permission;
  late List<FakeCamera> cameras;
  late PickDocument pick;
  late ProviderContainer container;

  CaptureDocumentState state() =>
      container.read(captureDocumentViewModelProvider);
  CaptureDocumentViewModel viewModel() =>
      container.read(captureDocumentViewModelProvider.notifier);
  CameraOffReason? offReason() => switch (state().stage) {
    CameraOff(:final reason) => reason,
    _ => null,
  };

  /// Opens the step and lets the first checks finish.
  Future<void> open(WidgetTester tester, {OpenCamera? openCamera}) async {
    container = ProviderContainer(
      overrides: [
        cameraPermissionProvider.overrideWithValue(permission),
        openCameraProvider.overrideWithValue(
          openCamera ??
              (_) async {
                cameras.add(FakeCamera(photo: tinyPng));
                return cameras.last;
              },
        ),
        pickDocumentProvider.overrideWithValue(() => pick()),
      ],
    );
    addTearDown(container.dispose);
    container.listen(captureDocumentViewModelProvider, (_, _) {});
    await tester.pump();
  }

  setUp(() {
    permission = FakeCameraPermission(CameraAccess.granted);
    cameras = [];
    pick = () async => null;
  });

  group('permission', () {
    testWidgets('never asks before the person agrees', (tester) async {
      permission = FakeCameraPermission(
        CameraAccess.denied,
        afterAsking: CameraAccess.granted,
      );
      await open(tester);
      expect(offReason(), CameraOffReason.notAsked);
      expect(permission.timesAsked, 0);

      await viewModel().allowCamera();
      expect(state().stage, isA<Scanning>());
      await tester.pump(_scanTime);
    });

    testWidgets('a no can be asked again', (tester) async {
      permission = FakeCameraPermission(CameraAccess.denied);
      await open(tester);
      await viewModel().allowCamera();

      expect(offReason(), CameraOffReason.denied);
      expect(cameras, isEmpty);
    });

    testWidgets('a final no leads to settings, and coming back starts the '
        'camera', (tester) async {
      permission = FakeCameraPermission(
        CameraAccess.denied,
        afterAsking: CameraAccess.blocked,
      );
      await open(tester);
      await viewModel().allowCamera();
      expect(offReason(), CameraOffReason.blocked);

      await viewModel().openSettings();
      expect(permission.openedSettings, isTrue);

      // Back without changing anything.
      await viewModel().resume();
      expect(offReason(), CameraOffReason.blocked);

      permission.access = CameraAccess.granted;
      await viewModel().resume();
      expect(state().stage, isA<Scanning>());
      await tester.pump(_scanTime);
    });

    testWidgets('a camera that will not start says so', (tester) async {
      await open(tester, openCamera: (_) async => null);
      expect(offReason(), CameraOffReason.unavailable);
    });
  });

  group('photo', () {
    testWidgets('waits for all four corners', (tester) async {
      await open(tester);
      await tester.pump(const Duration(milliseconds: 1800));
      expect((state().stage as Scanning).scan.found, hasLength(3));
      await viewModel().takePhoto();
      expect(state().stage, isA<Scanning>());

      await tester.pump(const Duration(milliseconds: 600));
      await viewModel().takePhoto();

      final document = (state().stage as Captured).document;
      expect(document.bytes, tinyPng);
      expect(document.type, DocumentType.passport);
      expect(document.fileName, isNull);
      expect(cameras.single.closed, isTrue);
    });

    testWidgets('a cut-off corner is named and blocks the photo', (
      tester,
    ) async {
      await open(tester);
      container
          .read(identityCheckModeProvider.notifier)
          .select(IdentityCheckMode.cornerCutOff);
      await viewModel().restart();
      await tester.pump(_scanTime);

      final stage = state().stage as Scanning;
      expect(stage.scan.cutOff, WmCorner.bottomRight);
      expect(stage.canTakePhoto, isFalse);
    });

    testWidgets('changing the document looks for corners again', (
      tester,
    ) async {
      await open(tester);
      await tester.pump(_scanTime);
      viewModel().selectType(DocumentType.nationalId);

      expect(state().type, DocumentType.nationalId);
      expect((state().stage as Scanning).scan.found, isEmpty);
      await tester.pump(_scanTime);
      expect((state().stage as Scanning).canTakePhoto, isTrue);
    });

    testWidgets('a failed photo can be taken again', (tester) async {
      await open(tester);
      await tester.pump(_scanTime);
      cameras.single.photo = null;
      await viewModel().takePhoto();
      expect((state().stage as Scanning).photoFailed, isTrue);

      cameras.single.photo = tinyPng;
      await viewModel().takePhoto();
      expect(state().stage, isA<Captured>());
    });

    testWidgets('retake opens the camera again and keeps the document type', (
      tester,
    ) async {
      await open(tester);
      viewModel().selectType(DocumentType.licence);
      await tester.pump(_scanTime);
      await viewModel().takePhoto();
      await viewModel().restart();

      expect(state().stage, isA<Scanning>());
      expect(state().type, DocumentType.licence);
      expect(cameras, hasLength(2));
      await tester.pump(_scanTime);
    });
  });

  group('upload', () {
    void choose(Uint8List bytes) =>
        pick = () async => (name: 'my-id', bytes: bytes);

    testWidgets('a good file gets the corner check, then is used', (
      tester,
    ) async {
      choose(utf8.encode('%PDF-1.7'));
      await open(tester);
      unawaited(viewModel().upload());
      await tester.pump();
      expect(state().stage, isA<Uploading>());
      await tester.pump(_scanTime);
      await tester.pump();

      final document = (state().stage as Captured).document;
      expect(document.format, DocumentFormat.pdf);
      expect(document.fileName, 'my-id');
      expect(cameras.single.closed, isTrue);
    });

    testWidgets('a file with a corner cut off is turned down', (tester) async {
      choose(tinyPng);
      await open(tester);
      container
          .read(identityCheckModeProvider.notifier)
          .select(IdentityCheckMode.cornerCutOff);
      unawaited(viewModel().upload());
      await tester.pump();
      await tester.pump(_scanTime);

      expect(state().uploadError, UploadError.cornerCutOff);
      expect(state().stage, isA<Scanning>());
      await tester.pump(_scanTime);
    });

    testWidgets('each problem is explained and the camera comes back', (
      tester,
    ) async {
      await open(tester);

      choose(utf8.encode('GIF89a'));
      await viewModel().upload();
      expect(state().uploadError, UploadError.wrongType);

      choose(Uint8List(maxDocumentBytes + 1));
      await viewModel().upload();
      expect(state().uploadError, UploadError.tooLarge);

      pick = () async => throw const UnreadableFile();
      await viewModel().upload();
      expect(state().uploadError, UploadError.unreadable);

      expect(state().stage, isA<Scanning>());
      await tester.pump(_scanTime);
      expect(
        state().uploadError,
        UploadError.unreadable,
        reason: 'finding corners must not hide the message',
      );
    });

    testWidgets('changing your mind shows no error', (tester) async {
      await open(tester);
      await viewModel().upload();
      expect(state().uploadError, isNull);
      expect(state().stage, isA<Scanning>());
      await tester.pump(_scanTime);
    });

    testWidgets('works without the camera, and a problem leaves it off', (
      tester,
    ) async {
      permission = FakeCameraPermission(CameraAccess.denied);
      choose(utf8.encode('GIF89a'));
      await open(tester);
      await viewModel().upload();

      expect(offReason(), CameraOffReason.notAsked);
      expect(state().uploadError, UploadError.wrongType);
    });
  });

  group('letting go of the camera', () {
    testWidgets('in the background, then opens it again', (tester) async {
      await open(tester);
      viewModel().pause();
      expect(cameras.single.closed, isTrue);

      await viewModel().resume();
      expect(cameras, hasLength(2));
      expect(state().stage, isA<Scanning>());
      await tester.pump(_scanTime);
    });

    testWidgets('resuming after the permission question does not start twice', (
      tester,
    ) async {
      permission = FakeCameraPermission(
        CameraAccess.denied,
        afterAsking: CameraAccess.granted,
      );
      await open(tester);
      final asking = viewModel().allowCamera();
      await viewModel().resume();
      await asking;

      expect(cameras, hasLength(1));
      expect(state().stage, isA<Scanning>());
      await tester.pump(_scanTime);
    });

    testWidgets('when leaving while it is still opening', (tester) async {
      final opening = Completer<CameraSource?>();
      await open(tester, openCamera: (_) => opening.future);
      container.dispose();

      final camera = FakeCamera();
      opening.complete(camera);
      await tester.pump();
      expect(camera.closed, isTrue);
    });
  });
}
