import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wire/core/fake_api/fake_api.dart';
import 'package:wire/core/result/result.dart';
import 'package:wire/features/identity/submit_identity/data/identity_repository.dart';
import 'package:wire/features/identity/submit_identity/domain/identity_decision.dart';
import 'package:wire/features/identity/submit_identity/domain/identity_evidence.dart';

final _evidence = IdentityEvidence(
  documentKind: 'passport',
  documentName: 'Passport',
  document: Uint8List(10),
  documentIsImage: true,
  selfie: Uint8List(10),
);

/// Answers with whatever [answer] holds.
class _ScriptedApi extends FakeApi {
  _ScriptedApi(this.answer)
    : super(
        bundle: rootBundle,
        now: DateTime.now,
        mode: () => FakeApiMode.normal,
        delay: Duration.zero,
      );

  final Map<String, Object?> answer;

  @override
  Future<Result<Map<String, Object?>>> submitIdentity({
    required String documentType,
    required int documentBytes,
    required int selfieBytes,
  }) async => Ok(answer);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<Result<IdentityDecision>> submit(Map<String, Object?> answer) =>
      ApiIdentityRepository(_ScriptedApi(answer)).submit(_evidence);

  test('the fake review verifies', () async {
    final result = await ApiIdentityRepository(
      FakeApi(
        bundle: rootBundle,
        now: DateTime.now,
        mode: () => FakeApiMode.normal,
        delay: Duration.zero,
      ),
    ).submit(_evidence);
    expect((result as Ok<IdentityDecision>).value, isA<IdentityVerified>());
  });

  test('reads in review', () async {
    final result = await submit({'status': 'in_review'});
    expect((result as Ok<IdentityDecision>).value, isA<IdentityInReview>());
  });

  test('reads a rejection and its reason', () async {
    final result = await submit({
      'status': 'rejected',
      'reason': 'selfie_mismatch',
    });
    final decision = (result as Ok<IdentityDecision>).value;
    expect(
      (decision as IdentityRejected).reason,
      RejectionReason.selfieMismatch,
    );
  });

  test('a reason it does not know is still a rejection', () async {
    final result = await submit({'status': 'rejected', 'reason': 'glare'});
    final decision = (result as Ok<IdentityDecision>).value;
    expect((decision as IdentityRejected).reason, RejectionReason.other);
  });

  test(
    'an answer it does not know fails, so it is never a rejection',
    () async {
      expect(
        await submit({'status': 'paused'}),
        isA<Failed<IdentityDecision>>(),
      );
    },
  );

  test('offline, the submission fails', () async {
    final result = await ApiIdentityRepository(
      FakeApi(
        bundle: rootBundle,
        now: DateTime.now,
        mode: () => FakeApiMode.offline,
        delay: Duration.zero,
      ),
    ).submit(_evidence);
    expect(result, isA<Failed<IdentityDecision>>());
  });
}
