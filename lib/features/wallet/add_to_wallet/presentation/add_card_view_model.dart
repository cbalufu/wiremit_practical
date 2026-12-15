import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/attempt_limiter/attempt_access.dart';
import '../../../../core/attempt_limiter/attempt_limiter.dart';
import '../../../../core/identity/identity_status.dart';
import '../../../../core/result/result.dart';
import '../data/card_in_wallet.dart';
import '../data/wallet_repository.dart';
import '../domain/add_card_answer.dart';
import 'add_card_state.dart';

/// Adds the card to the phone's wallet, for a customer with [identity].
class AddCardViewModel extends Notifier<AddCardState> {
  AddCardViewModel(this.identity);

  final IdentityStatus identity;

  AttemptLimiter get _limiter =>
      ref.read(attemptLimiterProvider('wallet').notifier);

  @override
  AddCardState build() {
    if (!canAddCard(identity)) return const AddCardLocked();
    if (ref.read(cardInWalletProvider)) return const AddCardAdded();
    return _fromAccess();
  }

  Future<void> submit(String code) async {
    if (state is! AddCardEnteringCode) return;
    if (_fromAccess() case final AddCardState blocked
        when blocked is! AddCardEnteringCode) {
      state = blocked;
      return;
    }

    state = const AddCardSending();
    final result = await ref.read(walletRepositoryProvider).addCard(code: code);
    if (!ref.mounted) return;

    switch (result) {
      case Failed():
        state = _fromAccess(offline: true);
      case Ok(value: AddCardAnswer.wrongCode):
        await _limiter.miss();
        state = _fromAccess(wrongCode: true);
      case Ok(value: AddCardAnswer.notEligible):
        // The code was right, so it isn't a miss.
        await _limiter.clear();
        state = const AddCardNotEligible();
      case Ok(value: AddCardAnswer.added):
        await _limiter.clear();
        await ref.read(cardInWalletProvider.notifier).markAdded();
        state = const AddCardAdded();
    }
  }

  AddCardState _fromAccess({bool wrongCode = false, bool offline = false}) =>
      switch (_limiter.check()) {
        Allowed(:final triesLeft) => AddCardEnteringCode(
          triesLeft: triesLeft,
          wrongCode: wrongCode,
          offline: offline,
        ),
        CoolingDown(:final until) => AddCardCoolingDown(until),
        DailyCap(:final until) => AddCardDailyCap(until),
      };
}

final addCardViewModelProvider =
    NotifierProvider.family<AddCardViewModel, AddCardState, IdentityStatus>(
      AddCardViewModel.new,
    );
