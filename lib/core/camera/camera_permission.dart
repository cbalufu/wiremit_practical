import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

enum CameraAccess {
  granted,

  /// Not given yet, but the phone may still ask.
  denied,

  /// The phone won't ask again: only its settings can change this.
  blocked,
}

/// Camera access on this phone. Tests replace it with a fake.
abstract interface class CameraPermission {
  /// Looks without asking. Android can't tell [CameraAccess.blocked] from
  /// [CameraAccess.denied] until [request] is called.
  Future<CameraAccess> check();

  Future<CameraAccess> request();

  Future<void> openSettings();
}

class DeviceCameraPermission implements CameraPermission {
  const DeviceCameraPermission();

  @override
  Future<CameraAccess> check() async => _access(await Permission.camera.status);

  @override
  Future<CameraAccess> request() async =>
      _access(await Permission.camera.request());

  @override
  Future<void> openSettings() => openAppSettings();

  CameraAccess _access(PermissionStatus status) => switch (status) {
    PermissionStatus.granted ||
    PermissionStatus.limited ||
    PermissionStatus.provisional => CameraAccess.granted,
    PermissionStatus.denied => CameraAccess.denied,
    PermissionStatus.permanentlyDenied ||
    PermissionStatus.restricted => CameraAccess.blocked,
  };
}

final cameraPermissionProvider = Provider<CameraPermission>(
  (ref) => const DeviceCameraPermission(),
);
