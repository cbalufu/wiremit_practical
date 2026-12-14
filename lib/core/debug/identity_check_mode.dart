import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How the mocked identity checks turn out. Only debug builds can change it.
enum IdentityCheckMode { pass, cornerCutOff }

class IdentityCheckModeSetting extends Notifier<IdentityCheckMode> {
  @override
  IdentityCheckMode build() => IdentityCheckMode.pass;

  void select(IdentityCheckMode mode) {
    if (kDebugMode) state = mode;
  }
}

final identityCheckModeProvider =
    NotifierProvider<IdentityCheckModeSetting, IdentityCheckMode>(
      IdentityCheckModeSetting.new,
    );
