import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/components.dart';
import 'package:wm_ui/tokens.dart';

import '../../../../core/device_auth/device_auth.dart';
import '../../../../core/identity/identity_status.dart';
import '../../../../core/result/result.dart';
import '../../add_to_wallet/data/card_in_wallet.dart';
import '../../add_to_wallet/domain/add_card_answer.dart';
import '../../add_to_wallet/presentation/confirm_add_card_screen.dart';
import '../data/card_secrets_repository.dart';
import '../domain/card_secrets.dart';
import 'card_reveal.dart';

/// The Card tab: the card, its details behind a fingerprint, face or
/// passcode, and adding it to the phone's wallet.
///
/// [identity] is null until the account has loaded.
class CardDetailsScreen extends ConsumerStatefulWidget {
  const CardDetailsScreen({
    super.key,
    required this.name,
    required this.last4,
    required this.identity,
    required this.onVerify,
  });

  final String name;
  final String last4;
  final IdentityStatus? identity;
  final VoidCallback onVerify;

  @override
  ConsumerState<CardDetailsScreen> createState() => _CardDetailsScreenState();
}

class _CardDetailsScreenState extends ConsumerState<CardDetailsScreen> {
  late final AppLifecycleListener _lifecycle;
  var _checking = false;
  String? _problem;

  CardReveal get _reveal => ref.read(cardRevealProvider.notifier);

  @override
  void initState() {
    super.initState();
    // Leaving the app hides the details, so they never show in the app
    // switcher or when the phone is picked up again.
    // Inactive covers the iOS app switcher, which snapshots the screen
    // before the app is hidden.
    _lifecycle = AppLifecycleListener(
      onInactive: () => _reveal.hide(),
      onHide: () => _reveal.hide(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _showDetails() async {
    setState(() {
      _checking = true;
      _problem = null;
    });
    final auth = await ref
        .read(deviceAuthProvider)
        .confirm('Confirm it\'s you to see your card details');
    String? problem;
    if (auth == DeviceAuthResult.confirmed) {
      switch (await ref.read(cardSecretsRepositoryProvider).getSecrets()) {
        case Ok(:final value):
          _reveal.show(value);
        case Failed():
          problem = 'We couldn\'t load your card details. Try again.';
      }
    } else {
      problem = switch (auth) {
        DeviceAuthResult.unavailable =>
          'Set a screen lock on your phone to see your card details.',
        DeviceAuthResult.lockedOut =>
          'Your phone has paused checks after too many tries. Unlock your '
              'phone, then try again.',
        _ => null,
      };
    }
    if (!mounted) return;
    setState(() {
      _checking = false;
      _problem = problem;
    });
  }

  void _addToWallet(WmWallet wallet) {
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) => ConfirmAddCardScreen(
            identity: widget.identity!,
            wallet: wallet,
            onDone: () => Navigator.of(context).pop(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final secrets = ref.watch(cardRevealProvider);

    return ListView(
      padding: const EdgeInsets.all(WmSpace.screen),
      children: [
        Semantics(
          header: true,
          child: Text('Your card', style: text.titleLarge),
        ),
        const SizedBox(height: WmSpace.lg),
        WmCardTile(name: widget.name, last4: widget.last4),
        const SizedBox(height: WmSpace.lg),
        if (secrets != null)
          _Details(secrets: secrets, onHide: _reveal.hide)
        else
          WmButton(
            label: 'Show card details',
            icon: Icons.visibility_outlined,
            variant: WmButtonVariant.secondary,
            loading: _checking,
            onPressed: _checking ? null : _showDetails,
          ),
        if (_problem case final problem?) ...[
          const SizedBox(height: WmSpace.md),
          WmBanner(
            icon: Icons.info_outline,
            tone: WmTone.warning,
            message: problem,
          ),
        ],
        const SizedBox(height: WmSpace.xl),
        _WalletSection(
          identity: widget.identity,
          onVerify: widget.onVerify,
          onAdd: _addToWallet,
        ),
      ],
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.secrets, required this.onHide});

  final CardSecrets secrets;
  final VoidCallback onHide;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    Widget row(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: WmSpace.xs),
      child: MergeSemantics(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: text.bodySmall),
            Flexible(child: SelectableText(value, style: text.titleMedium)),
          ],
        ),
      ),
    );

    return WmPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          row('Card number', secrets.number),
          row('Expires', secrets.expiry),
          row('Security code', secrets.cvv),
          const SizedBox(height: WmSpace.sm),
          Text('These hide again after 30 seconds.', style: text.bodySmall),
          const SizedBox(height: WmSpace.sm),
          WmButton(
            label: 'Hide details',
            variant: WmButtonVariant.text,
            onPressed: onHide,
          ),
        ],
      ),
    );
  }
}

class _WalletSection extends ConsumerWidget {
  const _WalletSection({
    required this.identity,
    required this.onVerify,
    required this.onAdd,
  });

  final IdentityStatus? identity;
  final VoidCallback onVerify;
  final ValueChanged<WmWallet> onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final wallet = WmWallet.of(context);
    final identity = this.identity;

    if (ref.watch(cardInWalletProvider)) {
      return Row(
        children: [
          WmStatusChip(label: 'In ${wallet.label}', tone: WmTone.success),
        ],
      );
    }

    final unlocked = identity != null && canAddCard(identity);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WmWalletButton(
          wallet: wallet,
          onPressed: unlocked ? () => onAdd(wallet) : null,
        ),
        if (!unlocked && identity != null) ...[
          const SizedBox(height: WmSpace.sm),
          Text(
            identity == IdentityStatus.inReview
                ? 'You can add your card once we\'ve checked your identity. '
                      'This usually takes a few minutes.'
                : 'Verify your identity to add your card to ${wallet.label}.',
            style: text.bodySmall,
          ),
          if (identity == IdentityStatus.notStarted)
            WmButton(
              label: 'Verify identity',
              variant: WmButtonVariant.text,
              onPressed: onVerify,
            ),
        ],
      ],
    );
  }
}
