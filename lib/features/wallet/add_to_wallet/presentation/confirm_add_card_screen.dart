import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/components.dart';
import 'package:wm_ui/tokens.dart';

import '../../../../core/formatters/dates.dart';
import '../../../../core/identity/identity_status.dart';
import 'add_card_state.dart';
import 'add_card_view_model.dart';
import 'resend_code.dart';

/// Agree to the terms and enter the code that was sent, then the card is added
/// to [wallet].
class ConfirmAddCardScreen extends ConsumerStatefulWidget {
  const ConfirmAddCardScreen({
    super.key,
    required this.identity,
    required this.wallet,
    required this.onDone,
  });

  final IdentityStatus identity;
  final WmWallet wallet;
  final VoidCallback onDone;

  @override
  ConsumerState<ConfirmAddCardScreen> createState() =>
      _ConfirmAddCardScreenState();
}

class _ConfirmAddCardScreenState extends ConsumerState<ConfirmAddCardScreen> {
  final _code = TextEditingController();
  var _agreed = false;

  /// Counts codes sent, so the resend wait starts again for each one.
  var _codesSent = 0;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final code = _code.text;
    _code.clear();
    await ref
        .read(addCardViewModelProvider(widget.identity).notifier)
        .submit(code);
  }

  /// Mocked: nothing is really sent.
  void _resend() {
    setState(() => _codesSent++);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('We\'ve sent you a new code.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(addCardViewModelProvider(widget.identity), (_, next) {
      // A wrong code sends a new one.
      if (next case AddCardEnteringCode(wrongCode: true)) {
        setState(() => _codesSent++);
      }
    });
    final state = ref.watch(addCardViewModelProvider(widget.identity));
    final wallet = widget.wallet.label;

    return Scaffold(
      appBar: AppBar(title: Text('Add to $wallet')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(WmSpace.screen),
          child: switch (state) {
            AddCardEnteringCode() => _form(context, state),
            AddCardSending() => _Sending(wallet: wallet),
            AddCardAdded() => WmMessageState(
              icon: Icons.check_circle_outline,
              tone: WmTone.success,
              title: 'Card added',
              message: 'Your card is in $wallet, ready to pay.',
              actionLabel: 'Done',
              onAction: widget.onDone,
            ),
            AddCardNotEligible() => WmMessageState(
              icon: Icons.credit_card_off_outlined,
              tone: WmTone.warning,
              title: 'This card can\'t be added',
              message:
                  '$wallet can\'t take this card right now. It still works '
                  'as normal, and you can pay with its details online. '
                  'Contact support if you think this is wrong.',
              actionLabel: 'Back to card',
              onAction: widget.onDone,
            ),
            AddCardCoolingDown(:final until) => WmMessageState(
              icon: Icons.timer_outlined,
              tone: WmTone.warning,
              title: 'Too many incorrect codes',
              message:
                  'For your security, try again at ${formatTime(until)}. '
                  'Your card is safe.',
              actionLabel: 'Back to card',
              onAction: widget.onDone,
            ),
            AddCardDailyCap(:final until) => WmMessageState(
              icon: Icons.lock_clock_outlined,
              tone: WmTone.error,
              title: 'Try again tomorrow',
              message:
                  'You\'ve reached today\'s limit for codes. You can try '
                  'again at ${formatTime(until)} tomorrow, or contact '
                  'support.',
              actionLabel: 'Back to card',
              onAction: widget.onDone,
            ),
            AddCardLocked() => WmMessageState(
              icon: Icons.lock_outline,
              title: 'Verify your identity first',
              message: 'Your card can be added once we know it\'s you.',
              actionLabel: 'Back to card',
              onAction: widget.onDone,
            ),
          },
        ),
      ),
    );
  }

  Widget _form(BuildContext context, AddCardEnteringCode state) {
    final text = Theme.of(context).textTheme;
    final error = state.wrongCode
        ? 'That code didn\'t match. We\'ve sent you a new one. '
              '${_tries(state.triesLeft)} left.'
        : state.offline
        ? 'We couldn\'t reach Wiremit. Your code wasn\'t used; try again.'
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Confirm it\'s you', style: text.titleLarge),
        const SizedBox(height: WmSpace.sm),
        Text(
          'We\'ve sent a 6-digit code to your phone. Enter it to add your '
          'card to ${widget.wallet.label}.',
          style: text.bodyMedium,
        ),
        const SizedBox(height: WmSpace.xl),
        WmCodeInput(
          controller: _code,
          label: 'Code',
          errorText: error,
          onChanged: (_) => setState(() {}),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ResendCode(key: ValueKey(_codesSent), onResend: _resend),
        ),
        const SizedBox(height: WmSpace.xl),
        CheckboxListTile(
          value: _agreed,
          onChanged: (value) => setState(() => _agreed = value ?? false),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(
            'I agree to the terms for using my Wiremit card in '
            '${widget.wallet.label}.',
            style: text.bodyMedium,
          ),
        ),
        const SizedBox(height: WmSpace.lg),
        WmButton(
          label: 'Add card',
          onPressed: _agreed && _code.text.length == 6 ? _submit : null,
        ),
      ],
    );
  }
}

String _tries(int n) => n == 1 ? '1 try' : '$n tries';

class _Sending extends StatelessWidget {
  const _Sending({required this.wallet});

  final String wallet;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Column(
      children: [
        const SizedBox(height: WmSpace.xl),
        const CircularProgressIndicator(),
        const SizedBox(height: WmSpace.lg),
        Text(
          'Adding your card to $wallet…',
          style: Theme.of(context).textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}
