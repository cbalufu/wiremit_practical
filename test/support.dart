import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:wire/core/camera/camera_permission.dart';
import 'package:wire/core/camera/camera_source.dart';
import 'package:wire/core/clock/clock.dart';
import 'package:wire/core/fake_api/fake_api.dart';
import 'package:wire/core/storage/secure_store.dart';

import 'identity/fakes.dart';

/// A Monday morning, so dates and the greeting come out the same every run.
final testNow = DateTime(2026, 12, 14, 8, 37);

/// Tests use a blocky stand-in font by default, which is wider than Poppins.
Future<void> loadPoppins() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final loader = FontLoader('packages/wm_ui/Poppins');
  for (final weight in ['Regular', 'Medium', 'SemiBold']) {
    final bytes = File('packages/wm_ui/fonts/Poppins-$weight.ttf')
        .readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

/// What the app overrides in `main`, with a pinned clock. [saved] is what an
/// earlier launch left in secure storage.
///
/// [clock], [cameraPermission] and [openCamera] replace the defaults.
Future<List<Override>> appOverrides({
  Map<String, String> saved = const {},
  DateTime Function()? clock,
  CameraPermission? cameraPermission,
  OpenCamera? openCamera,
}) async {
  // A cached asset belongs to the test that loaded it and hangs in the next.
  rootBundle.clear();
  FlutterSecureStorage.setMockInitialValues({...saved});
  return [
    secureStoreProvider.overrideWithValue(await SecureStore.open()),
    clockProvider.overrideWithValue(clock ?? () => testNow),
    cameraPermissionProvider.overrideWithValue(
      cameraPermission ?? FakeCameraPermission(CameraAccess.granted),
    ),
    openCameraProvider.overrideWithValue(
      openCamera ?? (_) async => FakeCamera(),
    ),
  ];
}

void setApiMode(WidgetTester tester, Type screen, FakeApiMode mode) =>
    ProviderScope.containerOf(tester.element(find.byType(screen)))
        .read(fakeApiModeProvider.notifier)
        .select(mode);

/// Lets the fake API answer. Skeletons never settle, so this pumps by time.
Future<void> waitForApi(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 1));
  await tester.pump();
}

/// A 360-wide phone, tall enough to lay out a whole screen at once.
void useTallPhone(WidgetTester tester, {double height = 2400}) {
  tester.view
    ..physicalSize = Size(360, height)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
