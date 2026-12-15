import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/secure_store.dart';

/// Whether the card is already in the phone's wallet, remembered between
/// launches so it is never offered twice.
class CardInWallet extends Notifier<bool> {
  static const _key = 'card_in_wallet';

  @override
  bool build() => ref.watch(secureStoreProvider).read(_key) == 'true';

  Future<void> markAdded() {
    state = true;
    return ref.read(secureStoreProvider).write(_key, 'true');
  }
}

final cardInWalletProvider = NotifierProvider<CardInWallet, bool>(
  CardInWallet.new,
);
