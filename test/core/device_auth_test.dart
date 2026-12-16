import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:wire/core/device_auth/device_auth.dart';

/// Answers the way the phone would: with [answer], or by throwing [error].
class _FakeLocalAuth extends Fake implements LocalAuthentication {
  _FakeLocalAuth({this.answer = true, this.error});

  final bool answer;
  final LocalAuthExceptionCode? error;
  bool? biometricOnly;

  @override
  Future<bool> authenticate({
    required String localizedReason,
    Iterable<Object> authMessages = const [],
    bool biometricOnly = false,
    bool sensitiveTransaction = true,
    bool persistAcrossBackgrounding = false,
  }) async {
    this.biometricOnly = biometricOnly;
    if (error case final code?) throw LocalAuthException(code: code);
    return answer;
  }
}

void main() {
  Future<DeviceAuthResult> confirm(_FakeLocalAuth auth) =>
      LocalDeviceAuth(auth).confirm('See your card details');

  test('confirms when the phone does', () async {
    expect(await confirm(_FakeLocalAuth()), DeviceAuthResult.confirmed);
  });

  test('lets the phone fall back to its own passcode', () async {
    final auth = _FakeLocalAuth();
    await confirm(auth);
    expect(auth.biometricOnly, isFalse);
  });

  test('treats a closed prompt as cancelled', () async {
    expect(
      await confirm(_FakeLocalAuth(answer: false)),
      DeviceAuthResult.cancelled,
    );
  });

  test('is unavailable on a phone with no screen lock', () async {
    expect(
      await confirm(
        _FakeLocalAuth(error: LocalAuthExceptionCode.noCredentialsSet),
      ),
      DeviceAuthResult.unavailable,
    );
  });

  test('reports when the phone has paused checks', () async {
    expect(
      await confirm(
        _FakeLocalAuth(error: LocalAuthExceptionCode.temporaryLockout),
      ),
      DeviceAuthResult.lockedOut,
    );
  });
}
