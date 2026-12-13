import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/components.dart';
import 'package:wm_ui/tokens.dart';

import '../../core/clock/clock.dart';
import '../../core/formatters/dates.dart';
import '../../core/identity/identity_status.dart';
import 'get_account/domain/account.dart';
import 'get_account/presentation/account_skeleton.dart';
import 'get_account/presentation/account_view_model.dart';
import 'get_account/presentation/balance_panel.dart';
import 'get_activity/presentation/activity_screen.dart';
import 'get_activity/presentation/activity_view_model.dart';
import 'get_activity/presentation/recent_activity.dart';
import 'identity_status/presentation/identity_banner.dart';

/// Home: the balance, the card, what it needs, and recent activity.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({
    super.key,
    required this.onVerify,
    required this.onOpenCard,
    required this.onSend,
  });

  final VoidCallback onVerify;
  final VoidCallback onOpenCard;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(accountViewModelProvider);
    final account = ref.read(accountViewModelProvider.notifier);
    final activity = ref.read(activityViewModelProvider.notifier);

    return RefreshIndicator(
      onRefresh: () => Future.wait([account.refresh(), activity.refresh()]),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(WmSpace.screen),
        children: [
          _Greeting(name: state is AccountReady ? state.account.firstName : ''),
          const SizedBox(height: WmSpace.lg),
          ...switch (state) {
            AccountLoading() => [const AccountSkeleton()],
            AccountFailed() => [
              WmPanel(
                child: WmMessageState(
                  icon: Icons.warning_amber_outlined,
                  tone: WmTone.warning,
                  title: 'We couldn\'t load your account',
                  message:
                      'Check your connection, then try again. '
                      'Your money is safe.',
                  actionLabel: 'Try again',
                  onAction: () {
                    account.retry();
                    activity.retry();
                  },
                ),
              ),
            ],
            AccountReady(:final account, :final outdated) => _account(
              account,
              outdated: outdated,
            ),
          },
          // One error is enough when nothing could be loaded.
          if (state is! AccountFailed) ...[
            const SizedBox(height: WmSpace.lg),
            RecentActivity(
              onSeeAll: () => _openActivity(context),
              onSend: onSend,
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _account(Account account, {required bool outdated}) => [
    if (outdated) ...[
      WmBanner(
        icon: Icons.cloud_off_outlined,
        tone: WmTone.neutral,
        message:
            'You\'re offline. This is your account as it was at '
            '${formatTime(account.updatedAt)}.',
      ),
      const SizedBox(height: WmSpace.lg),
    ],
    BalancePanel(account: account),
    const SizedBox(height: WmSpace.lg),
    if (account.identityStatus != IdentityStatus.verified) ...[
      IdentityBanner(status: account.identityStatus, onVerify: onVerify),
      const SizedBox(height: WmSpace.lg),
    ],
    WmCardTile(
      name: account.card.name,
      last4: account.card.last4,
      status: account.identityStatus == IdentityStatus.verified
          ? const WmStatusChip.active()
          : const WmStatusChip(label: 'Locked', tone: WmTone.neutral),
      onTap: onOpenCard,
    ),
  ];

  void _openActivity(BuildContext context) {
    final navigator = Navigator.of(context);
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => ActivityScreen(
          onSend: () {
            navigator.pop();
            onSend();
          },
        ),
      ),
    );
  }
}

class _Greeting extends ConsumerWidget {
  const _Greeting({required this.name});

  /// Empty until the account loads.
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      header: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(greetingAt(ref.watch(clockProvider)()), style: text.bodySmall),
          // Kept when empty so the page doesn't jump once the name arrives.
          Text(name, style: text.titleLarge),
        ],
      ),
    );
  }
}
