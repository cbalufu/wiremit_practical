import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/result/result.dart';
import '../data/account_repository.dart';
import '../domain/account.dart';

sealed class AccountState {
  const AccountState();
}

final class AccountLoading extends AccountState {
  const AccountLoading();
}

final class AccountReady extends AccountState {
  const AccountReady(this.account, {this.outdated = false});

  final Account account;

  /// The last refresh failed, so this is the account as it was.
  final bool outdated;
}

final class AccountFailed extends AccountState {
  const AccountFailed();
}

class AccountViewModel extends Notifier<AccountState> {
  @override
  AccountState build() {
    unawaited(refresh());
    return const AccountLoading();
  }

  /// Keeps showing the last account while it loads, and if it fails.
  Future<void> refresh() async {
    final result = await ref.read(accountRepositoryProvider).getAccount();
    if (!ref.mounted) return;
    state = switch ((result, state)) {
      (Ok(:final value), _) => AccountReady(value),
      (Failed(), AccountReady(:final account)) => AccountReady(
        account,
        outdated: true,
      ),
      (Failed(), _) => const AccountFailed(),
    };
  }

  Future<void> retry() {
    state = const AccountLoading();
    return refresh();
  }
}

final accountViewModelProvider =
    NotifierProvider<AccountViewModel, AccountState>(AccountViewModel.new);
