import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../clock/clock.dart';
import '../debug/debug_identity.dart';
import '../debug/identity_review_mode.dart';
import '../debug/wallet_check_mode.dart';
import '../result/result.dart';
import 'seeded_activity.dart';

/// How the fake API behaves. Only debug builds can change it.
enum FakeApiMode { normal, offline, noActivity }

/// Stands in for the whole backend: the one place to swap for a real one.
///
/// It answers with raw JSON after a delay, so repositories do the same work
/// they would over a network.
class FakeApi {
  FakeApi({
    required this.bundle,
    required this.now,
    required this.mode,
    this.verifiedForDebug = _no,
    this.notEligibleForDebug = _no,
    this.reviewForDebug = _verify,
    this.delay = const Duration(milliseconds: 800),
  });

  final AssetBundle bundle;
  final DateTime Function() now;
  final FakeApiMode Function() mode;

  /// A debug switch: answer as if identity were verified.
  final bool Function() verifiedForDebug;

  /// A debug switch: refuse the card for the phone's wallet.
  final bool Function() notEligibleForDebug;

  /// A debug switch: how the identity review decides.
  final IdentityReviewMode Function() reviewForDebug;
  final Duration delay;

  /// Fixed for the session so later pages line up with the first.
  late final DateTime _activityStart = now();

  /// Set by a submission, and kept for the session as a server would keep it.
  String? _identityStatus;

  Future<Result<Map<String, Object?>>> getDashboard() => _answer(() async {
    final json = await bundle.loadString('assets/data/dashboard.json');
    final dashboard = jsonDecode(json) as Map<String, Object?>;
    if (_identityStatus case final status?) {
      dashboard['identity_status'] = status;
    }
    if (verifiedForDebug()) dashboard['identity_status'] = 'verified';
    return dashboard;
  });

  /// The full card details. Sample values: never a real card.
  Future<Result<Map<String, Object?>>> getCardSecrets() => _answer(
    () async => {
      'number': '4000 1234 5678 4417',
      'expiry': '08/29',
      'cvv': '731',
    },
  );

  Future<Result<List<Map<String, Object?>>>> getActivity({
    required int offset,
    required int limit,
  }) => _answer(() async {
    if (mode() == FakeApiMode.noActivity) return const [];
    return [
      for (var i = offset; i < offset + limit && i < seededActivityCount; i++)
        seededActivity(i, now: _activityStart),
    ];
  });

  /// Asks to add the card to the phone's wallet with the confirmation [code].
  ///
  /// Mocked: "000000" is the one wrong code, and any other code adds the card
  /// unless the debug switch says the card isn't eligible.
  Future<Result<Map<String, Object?>>> addCardToWallet({
    required String code,
  }) => _answer(() async {
    if (code == '000000') return {'status': 'wrong_code'};
    if (notEligibleForDebug()) return {'status': 'not_eligible'};
    return {'status': 'added'};
  });

  /// Sends the document and the selfie for review.
  ///
  /// Mocked: only their kind and sizes are sent, nothing is kept, and the
  /// debug switch decides. A rejection leaves the status as it was.
  Future<Result<Map<String, Object?>>> submitIdentity({
    required String documentType,
    required int documentBytes,
    required int selfieBytes,
  }) => _answer(() async {
    switch (reviewForDebug()) {
      case IdentityReviewMode.verified:
        _identityStatus = 'verified';
        return {'status': 'verified'};
      case IdentityReviewMode.inReview:
        _identityStatus = 'in_review';
        return {'status': 'in_review'};
      case IdentityReviewMode.rejected:
        return {'status': 'rejected', 'reason': 'selfie_mismatch'};
    }
  });

  Future<Result<T>> _answer<T>(Future<T> Function() body) async {
    await Future<void>.delayed(delay);
    if (mode() == FakeApiMode.offline) return Failed<T>();
    return Ok(await body());
  }
}

bool _no() => false;

IdentityReviewMode _verify() => IdentityReviewMode.verified;

class FakeApiModeSetting extends Notifier<FakeApiMode> {
  @override
  FakeApiMode build() => FakeApiMode.normal;

  void select(FakeApiMode mode) {
    if (kDebugMode) state = mode;
  }
}

final fakeApiModeProvider = NotifierProvider<FakeApiModeSetting, FakeApiMode>(
  FakeApiModeSetting.new,
);

final fakeApiProvider = Provider<FakeApi>(
  (ref) => FakeApi(
    bundle: rootBundle,
    now: ref.watch(clockProvider),
    mode: () => ref.read(fakeApiModeProvider),
    verifiedForDebug: () =>
        ref.read(debugIdentityProvider) == DebugIdentity.verified,
    notEligibleForDebug: () =>
        ref.read(walletCheckModeProvider) == WalletCheckMode.notEligible,
    reviewForDebug: () => ref.read(identityReviewModeProvider),
  ),
);
