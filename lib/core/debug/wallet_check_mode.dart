import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How the mocked bank answers a request to add the card. Only debug builds
/// can change it.
enum WalletCheckMode { normal, notEligible }

class WalletCheckModeSetting extends Notifier<WalletCheckMode> {
  @override
  WalletCheckMode build() => WalletCheckMode.normal;

  void select(WalletCheckMode mode) {
    if (kDebugMode) state = mode;
  }
}

final walletCheckModeProvider =
    NotifierProvider<WalletCheckModeSetting, WalletCheckMode>(
      WalletCheckModeSetting.new,
    );
