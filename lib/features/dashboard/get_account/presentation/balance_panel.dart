import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/components.dart';
import 'package:wm_ui/tokens.dart';

import '../../../../core/formatters/dates.dart';
import '../domain/account.dart';
import 'balance_hidden.dart';

class BalancePanel extends ConsumerWidget {
  const BalancePanel({super.key, required this.account});

  final Account account;

  @override
  Widget build(BuildContext context, WidgetRef ref) => WmPanel(
    padding: const EdgeInsets.all(WmSpace.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WmAmountDisplay(
          label: 'Available balance',
          currency: account.balance.currency,
          amount: account.balance.amount,
          hidden: ref.watch(balanceHiddenProvider),
          onToggleHidden: ref.read(balanceHiddenProvider.notifier).toggle,
        ),
        const SizedBox(height: WmSpace.xs),
        Text(
          'Updated ${formatTime(account.updatedAt)}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    ),
  );
}
