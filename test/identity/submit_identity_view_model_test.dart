import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wire/core/result/result.dart';
import 'package:wire/features/identity/submit_identity/data/identity_repository.dart';
import 'package:wire/features/identity/submit_identity/domain/identity_decision.dart';
import 'package:wire/features/identity/submit_identity/domain/identity_evidence.dart';
import 'package:wire/features/identity/submit_identity/presentation/submit_identity_state.dart';
import 'package:wire/features/identity/submit_identity/presentation/submit_identity_view_model.dart';

import '../support.dart';

/// Answers with [next], and counts the calls.
class _ScriptedReview implements IdentityRepository {
  Result<IdentityDecision> next = const Ok(IdentityVerified());
  int calls = 0;

  @override
  Future<Result<IdentityDecision>> submit(IdentityEvidence evidence) async {
    calls++;
    return next;
  }
}

final _evidence = IdentityEvidence(
  documentKind: 'passport',
  documentName: 'Passport',
  document: Uint8List(10),
  documentIsImage: true,
  selfie: Uint8List(10),
);

const _rejected = Ok<IdentityDecision>(
  IdentityRejected(RejectionReason.selfieMismatch),
);

void main() {
  late _ScriptedReview review;
  late ProviderContainer container;

  SubmitIdentityState state() =>
      container.read(submitIdentityViewModelProvider);
  Future<void> submit() => container
      .read(submitIdentityViewModelProvider.notifier)
      .submit(_evidence);

  Future<void> open() async {
    container = ProviderContainer(
      overrides: [
        ...await appOverrides(),
        identityRepositoryProvider.overrideWithValue(review),
      ],
    );
    addTearDown(container.dispose);
    container.listen(submitIdentityViewModelProvider, (_, _) {});
  }

  /// A new visit to the review, as after going through the flow again.
  void reopen() => container.invalidate(submitIdentityViewModelProvider);

  setUp(() => review = _ScriptedReview());

  test('waits for the person to send', () async {
    await open();
    expect(state(), isA<SubmitReady>());
    expect(review.calls, 0);
  });

  test('shows the decision once verified', () async {
    await open();
    await submit();

    final decided = state() as SubmitDecided;
    expect(decided.decision, isA<IdentityVerified>());
  });

  test('shows when a person needs to look', () async {
    review.next = const Ok(IdentityInReview());
    await open();
    await submit();

    expect((state() as SubmitDecided).decision, isA<IdentityInReview>());
  });

  test('a rejection is a miss and says how many tries are left', () async {
    review.next = _rejected;
    await open();
    await submit();

    final decided = state() as SubmitDecided;
    expect(decided.decision, isA<IdentityRejected>());
    expect(decided.triesLeft, 2);
    expect(decided.retryAt, isNull);
  });

  test('no answer is not a miss and can be sent again', () async {
    review.next = const Failed();
    await open();
    await submit();
    expect((state() as SubmitReady).offline, isTrue);

    review.next = _rejected;
    await submit();
    expect((state() as SubmitDecided).triesLeft, 2);
  });

  test('a third rejection says when to come back', () async {
    review.next = _rejected;
    await open();
    for (var i = 0; i < 3; i++) {
      reopen();
      await submit();
    }

    final decided = state() as SubmitDecided;
    expect(decided.triesLeft, 0);
    expect(decided.retryAt, testNow.add(const Duration(minutes: 15)));

    reopen();
    expect(state(), isA<SubmitCoolingDown>());
    await submit();
    expect(review.calls, 3);
  });

  test('a pass clears earlier rejections', () async {
    review.next = _rejected;
    await open();
    await submit();

    review.next = const Ok(IdentityVerified());
    reopen();
    await submit();

    review.next = _rejected;
    reopen();
    await submit();
    expect((state() as SubmitDecided).triesLeft, 2);
  });

  test('sends only once at a time', () async {
    await open();
    final first = submit();
    await submit();
    await first;
    expect(review.calls, 1);
  });
}
