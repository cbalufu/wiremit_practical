import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wire/core/camera/camera_off_reason.dart';
import 'package:wire/core/camera/camera_permission.dart';
import 'package:wire/core/camera/camera_source.dart';
import 'package:wire/core/clock/clock.dart';
import 'package:wire/core/storage/secure_store.dart';
import 'package:wire/features/identity/liveness_check/data/face_detector.dart';
import 'package:wire/features/identity/liveness_check/domain/face_reading.dart';
import 'package:wire/features/identity/liveness_check/domain/liveness_prompt.dart';
import 'package:wire/features/identity/liveness_check/domain/liveness_session.dart';
import 'package:wire/features/identity/liveness_check/presentation/selfie_state.dart';
import 'package:wire/features/identity/liveness_check/presentation/selfie_view_model.dart';

import 'fakes.dart';

/// Readings sent by hand. A new [watch] replaces the last one's listener.
class _ManualDetector implements FaceDetector {
  final _readings = StreamController<FaceReading>.broadcast();
  LivenessPrompt Function()? asking;
  int watches = 0;

  @override
  Stream<FaceReading> watch(LivenessPrompt Function() asking) {
    this.asking = asking;
    watches++;
    return _readings.stream;
  }

  Future<void> send(FaceReading reading) async {
    _readings.add(reading);
    await pumpEventQueue();
  }
}

void main() {
  late FakeCameraPermission permission;
  late List<FakeCamera> cameras;
  late List<CameraFacing> facings;
  late _ManualDetector detector;
  late DateTime now;
  late ProviderContainer container;

  SelfieState state() => container.read(selfieViewModelProvider);
  SelfieViewModel viewModel() =>
      container.read(selfieViewModelProvider.notifier);

  Future<void> open({Uint8List? photo}) async {
    FlutterSecureStorage.setMockInitialValues({});
    final store = await SecureStore.open();
    container = ProviderContainer(
      overrides: [
        secureStoreProvider.overrideWithValue(store),
        clockProvider.overrideWithValue(() => now),
        cameraPermissionProvider.overrideWithValue(permission),
        openCameraProvider.overrideWithValue((facing) async {
          facings.add(facing);
          cameras.add(FakeCamera(photo: photo));
          return cameras.last;
        }),
        faceDetectorProvider.overrideWithValue(detector),
      ],
    );
    addTearDown(container.dispose);
    container.listen(selfieViewModelProvider, (_, _) {});
    await pumpEventQueue();
  }

  /// Opens the camera, then starts the prompts as the person would.
  Future<void> openAndStart({Uint8List? photo}) async {
    await open(photo: photo);
    viewModel().start();
  }

  Future<void> tryAgainAndStart() async {
    await viewModel().tryAgain();
    viewModel().start();
  }

  /// Holds the asked-for pose long enough to count.
  Future<void> doPose() async {
    final prompt = detector.asking!();
    await detector.send(OneFace(prompt));
    now = now.add(LivenessSession.holdFor);
    await detector.send(OneFace(prompt));
  }

  Future<void> passAll() async {
    for (var i = 0; i < 4; i++) {
      await doPose();
    }
  }

  Future<void> runOutOfTime() async {
    now = now.add(LivenessSession.promptTimeout + const Duration(seconds: 1));
    await detector.send(const OneFace());
  }

  setUp(() {
    permission = FakeCameraPermission(CameraAccess.granted);
    cameras = [];
    facings = [];
    detector = _ManualDetector();
    now = DateTime(2026, 12, 15, 9);
  });

  test('opens the front camera and asks for the first prompt', () async {
    await openAndStart(photo: tinyPng);

    expect(facings, [CameraFacing.front]);
    final checking = state() as SelfieChecking;
    expect(checking.session.step, 0);
    expect(detector.asking!(), checking.session.current);
  });

  test('waits for the person before the first prompt\'s time starts', () async {
    await open(photo: tinyPng);
    expect(state(), isA<SelfieReady>());
    expect(detector.watches, 0);

    now = now.add(const Duration(minutes: 1));
    viewModel().start();
    final checking = state() as SelfieChecking;
    expect(checking.session.stepStartedAt, now);
  });

  test('never asks for the camera before the person agrees', () async {
    permission = FakeCameraPermission(
      CameraAccess.denied,
      afterAsking: CameraAccess.granted,
    );
    await openAndStart(photo: tinyPng);

    expect(state(), isA<SelfieCameraOff>());
    expect((state() as SelfieCameraOff).reason, CameraOffReason.notAsked);
    expect(permission.timesAsked, 0);

    await viewModel().allowCamera();
    expect(state(), isA<SelfieReady>());
  });

  test(
    'passing every prompt takes the selfie and lets the camera go',
    () async {
      await openAndStart(photo: tinyPng);
      await passAll();

      expect((state() as SelfiePassed).photo, tinyPng);
      expect(cameras.single.closed, isTrue);
    },
  );

  test('running out of time is a miss', () async {
    await openAndStart(photo: tinyPng);
    await runOutOfTime();

    final missed = state() as SelfieMissed;
    expect(missed.why, SelfieMiss.timedOut);
    expect(missed.triesLeft, 2);
    expect(cameras.single.closed, isTrue);
  });

  test('a second face is a miss', () async {
    await openAndStart(photo: tinyPng);
    await doPose();
    await detector.send(const SeveralFaces());

    expect((state() as SelfieMissed).why, SelfieMiss.severalFaces);
  });

  test('the face out of frame too long is a miss', () async {
    await openAndStart(photo: tinyPng);
    await detector.send(const NoFace());
    now = now.add(const Duration(seconds: 2));
    await detector.send(const NoFace());

    expect((state() as SelfieMissed).why, SelfieMiss.faceLost);
  });

  test('trying again starts a new check with a new camera', () async {
    await openAndStart(photo: tinyPng);
    await runOutOfTime();
    await tryAgainAndStart();

    expect(state(), isA<SelfieChecking>());
    expect(cameras, hasLength(2));
    expect(detector.watches, 2);
  });

  test('a third miss starts the wait, and no camera opens', () async {
    await openAndStart(photo: tinyPng);
    for (var i = 0; i < 2; i++) {
      await runOutOfTime();
      await tryAgainAndStart();
    }
    await runOutOfTime();

    expect(state(), isA<SelfieCoolingDown>());
    await tryAgainAndStart();
    expect(state(), isA<SelfieCoolingDown>());
    expect(cameras, hasLength(3));
  });

  test('a pass clears earlier misses', () async {
    await openAndStart(photo: tinyPng);
    await runOutOfTime();
    await tryAgainAndStart();
    await passAll();
    expect(state(), isA<SelfiePassed>());

    await tryAgainAndStart();
    await runOutOfTime();
    expect((state() as SelfieMissed).triesLeft, 2);
  });

  test('a photo that fails is not a miss', () async {
    await openAndStart();
    await passAll();
    expect(state(), isA<SelfiePhotoFailed>());

    await tryAgainAndStart();
    await runOutOfTime();
    expect((state() as SelfieMissed).triesLeft, 2);
  });

  test('leaving the app ends the check without a miss', () async {
    await openAndStart(photo: tinyPng);
    await doPose();
    viewModel().pause();

    expect(state(), isA<SelfieStarting>());
    expect(cameras.single.closed, isTrue);

    await viewModel().resume();
    expect(state(), isA<SelfieReady>());
    viewModel().start();
    final checking = state() as SelfieChecking;
    expect(checking.session.step, 0);

    await runOutOfTime();
    expect((state() as SelfieMissed).triesLeft, 2);
  });
}
