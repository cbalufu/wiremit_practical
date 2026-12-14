import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'features/dashboard/dashboard_screen.dart';
import 'features/dashboard/get_account/presentation/account_view_model.dart';
import 'features/dashboard/get_activity/presentation/activity_view_model.dart';
import 'features/identity/identity_flow.dart';
import 'features/profile/profile_screen.dart';
import 'features/send/send_screen.dart';
import 'features/wallet/card_details_screen.dart';

enum _Tab { home, send, card, profile }

/// The four tabs, and the only place that knows how one feature leads to
/// another.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  var _tab = _Tab.home;

  void _show(_Tab tab) => setState(() => _tab = tab);

  void _reloadHome() {
    ref
      ..invalidate(accountViewModelProvider)
      ..invalidate(activityViewModelProvider);
    _show(_Tab.home);
  }

  @override
  Widget build(BuildContext context) {
    // Labels need room, so past a point only the icons stay. Screen readers
    // still get the names.
    final showLabels = MediaQuery.textScalerOf(context).scale(10) <= 13;

    return PopScope(
      canPop: _tab == _Tab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _show(_Tab.home);
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: IndexedStack(
            index: _tab.index,
            children: [
              DashboardScreen(
                onVerify: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    fullscreenDialog: true,
                    builder: (_) => const IdentityFlow(),
                  ),
                ),
                onOpenCard: () => _show(_Tab.card),
                onSend: () => _show(_Tab.send),
              ),
              const SendScreen(),
              const CardDetailsScreen(),
              ProfileScreen(onReload: _reloadHome),
            ],
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab.index,
          onDestinationSelected: (i) => _show(_Tab.values[i]),
          labelBehavior: showLabels
              ? NavigationDestinationLabelBehavior.alwaysShow
              : NavigationDestinationLabelBehavior.alwaysHide,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.arrow_upward),
              label: 'Send',
            ),
            NavigationDestination(icon: Icon(Icons.credit_card), label: 'Card'),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
