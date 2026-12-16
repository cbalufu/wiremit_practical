import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How the mocked identity review decides. Only debug builds can change it.
enum IdentityReviewMode { verified, inReview, rejected }

class IdentityReviewModeSetting extends Notifier<IdentityReviewMode> {
  @override
  IdentityReviewMode build() => IdentityReviewMode.verified;

  void select(IdentityReviewMode mode) {
    if (kDebugMode) state = mode;
  }
}

final identityReviewModeProvider =
    NotifierProvider<IdentityReviewModeSetting, IdentityReviewMode>(
      IdentityReviewModeSetting.new,
    );
