import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wire/core/debug/identity_review_mode.dart';
import 'package:wire/core/fake_api/fake_api.dart';
import 'package:wire/core/fake_api/seeded_activity.dart';
import 'package:wire/core/result/result.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final now = DateTime(2026, 12, 14, 8, 37);

  FakeApi api([FakeApiMode mode = FakeApiMode.normal]) => FakeApi(
    bundle: rootBundle,
    now: () => now,
    mode: () => mode,
    delay: Duration.zero,
  );

  List<Map<String, Object?>> rows(Result<List<Map<String, Object?>>> result) =>
      (result as Ok<List<Map<String, Object?>>>).value;

  test('activity is the same every time', () {
    for (final index in [0, 7, 999]) {
      expect(seededActivity(index, now: now), seededActivity(index, now: now));
    }
  });

  test('all 1,000 items run newest first, none in the future', () {
    final times = [
      for (var i = 0; i < seededActivityCount; i++)
        DateTime.parse(seededActivity(i, now: now)['occurred_at']! as String),
    ];

    expect(times.first.isAfter(now), isFalse);
    for (var i = 1; i < times.length; i++) {
      expect(times[i].isBefore(times[i - 1]), isTrue, reason: 'item $i');
    }
  });

  test('pages join up and stop at the end', () async {
    final first = rows(await api().getActivity(offset: 0, limit: 50));
    final second = rows(await api().getActivity(offset: 50, limit: 50));
    final last = rows(await api().getActivity(offset: 980, limit: 50));

    expect(first, hasLength(50));
    expect(second.first['id'], 'txn_0050');
    expect(last, hasLength(20));
  });

  test('offline, every call fails', () async {
    final offline = api(FakeApiMode.offline);

    expect(await offline.getDashboard(), isA<Failed<Object?>>());
    expect(
      await offline.getActivity(offset: 0, limit: 50),
      isA<Failed<Object?>>(),
    );
  });

  Future<Map<String, Object?>> dashboard(FakeApi api) async =>
      (await api.getDashboard() as Ok<Map<String, Object?>>).value;

  test('identity comes from the data unless debug says verified', () async {
    expect((await dashboard(api()))['identity_status'], 'not_started');

    final verified = FakeApi(
      bundle: rootBundle,
      now: () => now,
      mode: () => FakeApiMode.normal,
      verifiedForDebug: () => true,
      delay: Duration.zero,
    );
    expect((await dashboard(verified))['identity_status'], 'verified');
  });

  test('card details are the sample card, ending 4417', () async {
    final secrets =
        (await api().getCardSecrets() as Ok<Map<String, Object?>>).value;
    expect(secrets['number'], endsWith('4417'));
    expect(secrets['expiry'], '08/29');
  });

  test('refuses the card only when debug says it is not eligible', () async {
    Future<Object?> status(FakeApi api, String code) async =>
        (await api.addCardToWallet(
          code: code,
        ) as Ok<Map<String, Object?>>).value['status'];

    final refusing = FakeApi(
      bundle: rootBundle,
      now: () => now,
      mode: () => FakeApiMode.normal,
      notEligibleForDebug: () => true,
      delay: Duration.zero,
    );
    expect(await status(api(), '123456'), 'added');
    expect(await status(refusing, '123456'), 'not_eligible');
    expect(await status(refusing, '000000'), 'wrong_code');
  });

  test('a submission is decided and Home then shows the new status', () async {
    final fake = api();
    final before = (await fake.getDashboard()) as Ok<Map<String, Object?>>;
    expect(before.value['identity_status'], 'not_started');

    final answer = await fake.submitIdentity(
      documentType: 'passport',
      documentBytes: 1000,
      selfieBytes: 1000,
    );
    expect((answer as Ok<Map<String, Object?>>).value['status'], 'verified');

    final after = (await fake.getDashboard()) as Ok<Map<String, Object?>>;
    expect(after.value['identity_status'], 'verified');
  });

  test('offline, a submission fails', () async {
    final fake = api(FakeApiMode.offline);
    final answer = await fake.submitIdentity(
      documentType: 'passport',
      documentBytes: 1000,
      selfieBytes: 1000,
    );
    expect(answer, isA<Failed<Map<String, Object?>>>());
  });

  test('the debug switch can ask for more time or reject', () async {
    Future<(Object?, Object?)> review(IdentityReviewMode mode) async {
      final fake = FakeApi(
        bundle: rootBundle,
        now: () => now,
        mode: () => FakeApiMode.normal,
        reviewForDebug: () => mode,
        delay: Duration.zero,
      );
      final answer = await fake.submitIdentity(
        documentType: 'passport',
        documentBytes: 1000,
        selfieBytes: 1000,
      );
      final home = (await fake.getDashboard()) as Ok<Map<String, Object?>>;
      return (
        (answer as Ok<Map<String, Object?>>).value['status'],
        home.value['identity_status'],
      );
    }

    expect(await review(IdentityReviewMode.inReview), (
      'in_review',
      'in_review',
    ));
    // A rejection leaves Home as it was.
    expect(await review(IdentityReviewMode.rejected), (
      'rejected',
      'not_started',
    ));
  });
}
