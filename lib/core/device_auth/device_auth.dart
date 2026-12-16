import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

enum DeviceAuthResult {
  confirmed,

  /// The person closed the prompt. Nothing to report.
  cancelled,

  /// The phone has no screen lock, so nobody can be checked.
  unavailable,

  /// Too many failed tries; the phone itself has paused checks for a while.
  lockedOut,
}

/// Asks the phone to confirm it's the owner: fingerprint or face first, with
/// the phone's own PIN, pattern or passcode as the fallback.
abstract interface class DeviceAuth {
  Future<DeviceAuthResult> confirm(String reason);
}

class LocalDeviceAuth implements DeviceAuth {
  LocalDeviceAuth([LocalAuthentication? auth])
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<DeviceAuthResult> confirm(String reason) async {
    try {
      final ok = await _auth.authenticate(
        localizedReason: reason,
        // Biometrics aren't required: the phone's passcode is just as strong
        // and works for people who can't use a fingerprint or face.
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );
      return ok ? DeviceAuthResult.confirmed : DeviceAuthResult.cancelled;
    } on LocalAuthException catch (e) {
      return switch (e.code) {
        LocalAuthExceptionCode.noCredentialsSet ||
        LocalAuthExceptionCode.noBiometricHardware ||
        LocalAuthExceptionCode.uiUnavailable => DeviceAuthResult.unavailable,
        LocalAuthExceptionCode.temporaryLockout ||
        LocalAuthExceptionCode.biometricLockout => DeviceAuthResult.lockedOut,
        _ => DeviceAuthResult.cancelled,
      };
    }
  }
}

final deviceAuthProvider = Provider<DeviceAuth>((ref) => LocalDeviceAuth());
