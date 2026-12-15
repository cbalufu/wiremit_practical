import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How the simulated selfie check turns out. Only debug builds can change it.
enum SelfieCheckMode { pass, timesOut, secondFace }

class SelfieCheckModeSetting extends Notifier<SelfieCheckMode> {
  @override
  SelfieCheckMode build() => SelfieCheckMode.pass;

  void select(SelfieCheckMode mode) {
    if (kDebugMode) state = mode;
  }
}

final selfieCheckModeProvider =
    NotifierProvider<SelfieCheckModeSetting, SelfieCheckMode>(
      SelfieCheckModeSetting.new,
    );
