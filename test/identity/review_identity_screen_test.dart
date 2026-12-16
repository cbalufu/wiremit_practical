import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wire/core/result/result.dart';
import 'package:wire/features/identity/submit_identity/data/identity_repository.dart';
import 'package:wire/features/identity/submit_identity/domain/identity_decision.dart';
import 'package:wire/features/identity/submit_identity/domain/identity_evidence.dart';
import 'package:wire/features/identity/submit_identity/presentation/review_identity_screen.dart';
import 'package:wire/features/identity/submit_identity/presentation/submit_identity_view_model.dart';
import 'package:wm_ui/tokens.dart';

import '../support.dart';
import 'fakes.dart';

class _ScriptedReview implements IdentityRepository {
  Result<IdentityDecision> next = const Ok(IdentityVerified());

  @override
  Future<Result<IdentityDecision>> submit(IdentityEvidence evidence) async =>
      next;
}

IdentityEvidence _evidence({bool pdf = false}) => IdentityEvidence(
  documentKind: 'passport',
  documentName: 'Passport',
  document: tinyPng,
  documentIsImage: !pdf,
  selfie: tinyPng,
);

void main() {
  setUpAll(loadPoppins);

  late _ScriptedReview review;
  late int startedAgain;
  late int finished;

  setUp(() {
    review = _ScriptedReview();
    startedAgain = 0;
    finished = 0;
  });

  Future<void> pumpScreen(WidgetTester tester, {bool pdf = false}) async {
    useTallPhone(tester, height: 900);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...await appOverrides(),
          identityRepositoryProvider.overrideWithValue(review),
        ],
        child: MaterialApp(
          theme: WmTheme.light,
          home: ReviewIdentityScreen(
            evidence: _evidence(pdf: pdf),
            onStartAgain: () => startedAgain++,
            onFinished: () => finished++,
          ),
        ),
      ),
    );
  }

  Future<void> send(WidgetTester tester) async {
    await tester.tap(find.text('Send for review'));
    await tester.pump();
    await tester.pump();
  }

  /// Leaves and comes back, as going through the flow again does.
  void revisit(WidgetTester tester) => ProviderScope.containerOf(
    tester.element(find.byType(ReviewIdentityScreen)),
  ).invalidate(submitIdentityViewModelProvider);

  testWidgets('shows the document and the selfie before sending', (
    tester,
  ) async {
    await pumpScreen(tester);

    expect(find.text('Check and send'), findsOneWidget);
    expect(find.bySemanticsLabel('Your Passport'), findsOneWidget);
    expect(find.bySemanticsLabel('Your selfie'), findsOneWidget);
  });

  testWidgets('shows a PDF as a file', (tester) async {
    await pumpScreen(tester, pdf: true);
    expect(find.bySemanticsLabel('Your Passport, a PDF'), findsOneWidget);
  });

  testWidgets('says the person is verified, then leaves', (tester) async {
    await pumpScreen(tester);
    await send(tester);

    expect(find.text('You\'re verified'), findsOneWidget);
    await tester.tap(find.text('Done'));
    expect(finished, 1);
  });

  testWidgets('says when a person needs to look', (tester) async {
    review.next = const Ok(IdentityInReview());
    await pumpScreen(tester);
    await send(tester);

    expect(find.text('We\'re checking your details'), findsOneWidget);
  });

  testWidgets('a rejection says why, with the tries left', (tester) async {
    review.next = const Ok(IdentityRejected(RejectionReason.selfieMismatch));
    await pumpScreen(tester);
    await send(tester);

    expect(find.text('We couldn\'t verify you'), findsOneWidget);
    expect(find.textContaining('didn\'t match'), findsOneWidget);
    expect(find.textContaining('You have 2 tries left.'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    expect(startedAgain, 1);
  });

  testWidgets('a third rejection says when to come back', (tester) async {
    review.next = const Ok(IdentityRejected(RejectionReason.documentUnclear));
    await pumpScreen(tester);
    for (var i = 0; i < 3; i++) {
      if (i > 0) {
        revisit(tester);
        await tester.pump();
      }
      await send(tester);
    }

    expect(find.textContaining('you can try again at'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    await tester.tap(find.text('Back to home'));
    expect(finished, 1);
  });

  testWidgets('no answer says so and can be sent again', (tester) async {
    review.next = const Failed();
    await pumpScreen(tester);
    await send(tester);

    expect(find.textContaining('couldn\'t send your details'), findsOneWidget);

    review.next = const Ok(IdentityVerified());
    await send(tester);
    expect(find.text('You\'re verified'), findsOneWidget);
  });

  testWidgets('start again goes back for new photos', (tester) async {
    await pumpScreen(tester);
    await tester.tap(find.text('Start again'));
    expect(startedAgain, 1);
  });
}
