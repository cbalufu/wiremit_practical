import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/secure_store.dart';

/// Whether the balance is hidden, remembered between launches.
class BalanceHidden extends Notifier<bool> {
  static const _key = 'balance_hidden';

  @override
  bool build() => ref.watch(secureStoreProvider).read(_key) == 'true';

  void toggle() {
    state = !state;
    unawaited(ref.read(secureStoreProvider).write(_key, '$state'));
  }
}

final balanceHiddenProvider = NotifierProvider<BalanceHidden, bool>(
  BalanceHidden.new,
);
