import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/fake_api/fake_api.dart';
import '../../../../core/result/result.dart';
import '../domain/identity_decision.dart';
import '../domain/identity_evidence.dart';

abstract interface class IdentityRepository {
  Future<Result<IdentityDecision>> submit(IdentityEvidence evidence);
}

class ApiIdentityRepository implements IdentityRepository {
  const ApiIdentityRepository(this._api);

  final FakeApi _api;

  @override
  Future<Result<IdentityDecision>> submit(IdentityEvidence evidence) async =>
      switch (await _api.submitIdentity(
        documentType: evidence.documentKind,
        documentBytes: evidence.document.length,
        selfieBytes: evidence.selfie.length,
      )) {
        Ok(:final value) => switch (value['status']) {
          'verified' => const Ok(IdentityVerified()),
          'in_review' => const Ok(IdentityInReview()),
          'rejected' => Ok(
            IdentityRejected(switch (value['reason']) {
              'selfie_mismatch' => RejectionReason.selfieMismatch,
              'document_unclear' => RejectionReason.documentUnclear,
              _ => RejectionReason.other,
            }),
          ),
          // An answer this app doesn't know mustn't count as a rejection.
          _ => const Failed(),
        },
        Failed() => const Failed(),
      };
}

final identityRepositoryProvider = Provider<IdentityRepository>(
  (ref) => ApiIdentityRepository(ref.watch(fakeApiProvider)),
);
