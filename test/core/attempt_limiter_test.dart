import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wire/core/attempt_limiter/attempt_access.dart';
import 'package:wire/core/attempt_limiter/attempt_limiter.dart';
import 'package:wire/core/clock/clock.dart';
import 'package:wire/core/storage/secure_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late DateTime now;

  setUp(() {
    now = DateTime(2026, 12, 14, 9);
    FlutterSecureStorage.setMockInitialValues({});
  });

  /// Opens the app again with whatever is in storage.
  Future<ProviderContainer> launch() async => ProviderContainer.test(
    overrides: [
      secureStoreProvider.overrideWithValue(await SecureStore.open()),
      clockProvider.overrideWithValue(() => now),
    ],
  );

  test('a wait survives a restart and ends on time', () async {
    await _missThreeTimes(_limiter(await launch(), 'identity'));

    final restarted = _limiter(await launch(), 'identity');
    expect(
      restarted.check(),
      isA<CoolingDown>().having(
        (access) => access.until,
        'until',
        DateTime(2026, 12, 14, 9, 15),
      ),
    );

    now = DateTime(2026, 12, 14, 9, 15);
    expect(restarted.check(), _allowedWith(3));
  });

  test('restarting between rounds still reaches the daily cap', () async {
    await _missThreeTimes(_limiter(await launch(), 'identity'));

    now = DateTime(2026, 12, 14, 9, 15);
    await _missThreeTimes(_limiter(await launch(), 'identity'));

    expect(
      _limiter(await launch(), 'identity').check(),
      isA<DailyCap>().having(
        (access) => access.until,
        'until',
        DateTime(2026, 12, 15, 9),
      ),
    );
  });

  test('each check has its own count', () async {
    final container = await launch();
    await _missThreeTimes(_limiter(container, 'identity'));
    expect(_limiter(container, 'identity').check(), isA<CoolingDown>());
    expect(_limiter(container, 'wallet').check(), _allowedWith(3));
  });

  test('a right answer clears the count for good', () async {
    final limiter = _limiter(await launch(), 'identity');
    await limiter.miss();
    await limiter.miss();
    expect(limiter.check(), _allowedWith(1));

    await limiter.clear();
    expect(limiter.check(), _allowedWith(3));
    expect(_limiter(await launch(), 'identity').check(), _allowedWith(3));
  });

  for (final saved in ['oops', '{}', '[]']) {
    test('unreadable data starts fresh: $saved', () async {
      FlutterSecureStorage.setMockInitialValues({'attempts_identity': saved});
      expect(_limiter(await launch(), 'identity').check(), _allowedWith(3));
    });
  }
}

AttemptLimiter _limiter(ProviderContainer container, String name) =>
    container.read(attemptLimiterProvider(name).notifier);

Future<void> _missThreeTimes(AttemptLimiter limiter) async {
  for (var i = 0; i < 3; i++) {
    await limiter.miss();
  }
}

Matcher _allowedWith(int tries) =>
    isA<Allowed>().having((access) => access.triesLeft, 'triesLeft', tries);
