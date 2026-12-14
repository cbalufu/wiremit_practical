import 'package:material_ui/material_ui.dart';

import '../../components.dart';
import '../../tokens.dart';

/// A component and the states worth looking at, by name.
class GallerySample {
  const GallerySample(this.title, this.states);

  final String title;
  final Map<String, WidgetBuilder> states;
}

void _noop() {}

final List<GallerySample> gallerySamples = [
  GallerySample('Type scale', {
    'Display': (_) => const Text('USD 1,240.50', style: WmType.display),
    'Title': (_) => const Text('Confirm it\'s you', style: WmType.title),
    'Heading': (_) => const Text('Recent activity', style: WmType.heading),
    'Body': (_) =>
        const Text('Your money is safe with us.', style: WmType.body),
    'Caption': (_) => const Text('Updated 08:12', style: WmType.caption),
  }),
  GallerySample('Buttons', {
    'Primary': (_) => const WmButton(label: 'Continue', onPressed: _noop),
    'Primary, with icon': (_) => const WmButton(
      label: 'Send money',
      icon: Icons.arrow_upward,
      onPressed: _noop,
    ),
    'Primary, loading': (_) =>
        const WmButton(label: 'Submitting', onPressed: _noop, loading: true),
    'Primary, disabled': (_) =>
        const WmButton(label: 'Submit', onPressed: null),
    'Secondary': (_) => const WmButton(
      label: 'Upload a file',
      variant: WmButtonVariant.secondary,
      onPressed: _noop,
    ),
    'Secondary, disabled': (_) => const WmButton(
      label: 'Upload a file',
      variant: WmButtonVariant.secondary,
      onPressed: null,
    ),
    'Text': (_) => const WmButton(
      label: 'Do it later',
      variant: WmButtonVariant.text,
      onPressed: _noop,
    ),
    'Text, disabled': (_) => const WmButton(
      label: 'Do it later',
      variant: WmButtonVariant.text,
      onPressed: null,
    ),
  }),
  GallerySample('Wallet button', {
    for (final wallet in WmWallet.values) ...{
      wallet.label: (_) => WmWalletButton(wallet: wallet, onPressed: _noop),
      '${wallet.label}, locked': (_) =>
          WmWalletButton(wallet: wallet, onPressed: null),
    },
  }),
  GallerySample('Amount display', {
    'Tap the eye to hide it': (_) => const _AmountSample(),
    'Very long amount': (_) => const WmAmountDisplay(
      currency: 'USD',
      amount: '1,234,567,890.50',
      label: 'Available balance',
    ),
  }),
  GallerySample('Status chip', {
    'Every status': (_) => const Wrap(
      spacing: WmSpace.sm,
      runSpacing: WmSpace.sm,
      children: [
        WmStatusChip.paid(),
        WmStatusChip.active(),
        WmStatusChip.pending(),
        WmStatusChip.failed(),
        WmStatusChip.cancelled(),
      ],
    ),
  }),
  GallerySample('Card tile', {
    'Active': (_) => const WmCardTile(
      name: 'Wiremit Visa',
      last4: '4417',
      status: WmStatusChip.active(),
      onTap: _noop,
    ),
    'Locked': (_) => const WmCardTile(
      name: 'Wiremit Visa',
      last4: '4417',
      status: WmStatusChip(label: 'Locked', tone: WmTone.neutral),
      onTap: _noop,
    ),
    'Not tappable': (_) =>
        const WmCardTile(name: 'Wiremit Visa', last4: '4417'),
  }),
  GallerySample('List row', {
    'Activity': (_) => const WmPanel(
      child: Column(
        children: [
          WmListRow(
            initials: 'TM',
            title: 'Tariro M.',
            subtitle: 'Today, 08:12',
            amount: 'USD 100.00',
            status: WmStatusChip.paid(),
            onTap: _noop,
          ),
          Divider(),
          WmListRow(
            initials: 'CN',
            title: 'Chipo N.',
            subtitle: 'Yesterday',
            amount: 'USD 45.00',
            status: WmStatusChip.pending(),
            onTap: _noop,
          ),
          Divider(),
          WmListRow(
            initials: 'ZE',
            title: 'ZESA token for the house in Mutare',
            subtitle: 'Monday',
            amount: 'USD 20.00',
            status: WmStatusChip.failed(),
            onTap: _noop,
          ),
        ],
      ),
    ),
  }),
  GallerySample('Panel', {
    'With padding': (_) => const WmPanel(
      padding: EdgeInsets.all(WmSpace.lg),
      child: Text('Anything can go in here.', style: WmType.body),
    ),
  }),
  GallerySample('Segmented control', {
    'Two options': (_) => const _SegmentSample(['Light', 'Dark']),
    'Three options': (_) =>
        const _SegmentSample(['Passport', 'National ID', 'Licence']),
  }),
  GallerySample('Code input', {
    'Empty': (_) => const _CodeSample(),
    'Partly filled': (_) => const _CodeSample(code: '428'),
    'Error': (_) => const _CodeSample(
      code: '000000',
      error: 'That code didn\'t work. We\'ve sent a new one.',
    ),
    'Disabled': (_) => const _CodeSample(code: '428193', enabled: false),
  }),
  GallerySample('Camera frame', {
    'Nothing found': (_) => const WmCameraFrame(child: _CameraStandIn()),
    'Three corners found': (_) => const WmCameraFrame(
      found: {WmCorner.topLeft, WmCorner.topRight, WmCorner.bottomRight},
      child: _CameraStandIn(),
    ),
    'Corner cut off': (_) => const WmCameraFrame(
      found: {WmCorner.topLeft, WmCorner.topRight, WmCorner.bottomLeft},
      cutOff: WmCorner.bottomRight,
      child: _CameraStandIn(),
    ),
    'Ready': (_) => WmCameraFrame(
      found: WmCorner.values.toSet(),
      child: const _CameraStandIn(),
    ),
  }),
  GallerySample('Step indicator', {
    for (var step = 1; step <= 3; step++)
      'On step $step': (_) => WmStepIndicator(current: step, total: 3),
    'With a name': (_) =>
        const WmStepIndicator(current: 1, total: 3, label: 'Identity document'),
  }),
  GallerySample('Banner', {
    'Warning, with action': (_) => const WmBanner(
      icon: Icons.lock_outline,
      message: 'Verify your identity to unlock your card',
      actionLabel: 'Verify',
      onAction: _noop,
    ),
    'Success': (_) => const WmBanner(
      icon: Icons.check,
      tone: WmTone.success,
      message: 'You\'re verified. Your card is unlocked.',
    ),
    'Error': (_) => const WmBanner(
      icon: Icons.error_outline,
      tone: WmTone.error,
      message: 'We couldn\'t verify you today.',
      actionLabel: 'Contact support',
      onAction: _noop,
    ),
    'Offline': (_) => const WmBanner(
      icon: Icons.cloud_off_outlined,
      tone: WmTone.neutral,
      message: 'You\'re offline. This is your account as it was at 08:12.',
    ),
  }),
  GallerySample('Loading, empty and error', {
    'Loading': (_) => const WmSkeletonGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WmSkeleton(width: 120),
          SizedBox(height: WmSpace.sm),
          WmSkeleton(width: 220, height: 32),
        ],
      ),
    ),
    'Empty': (_) => const WmPanel(
      child: WmMessageState(
        icon: Icons.arrow_upward,
        title: 'No activity yet',
        message: 'When you send or receive money, it shows up here.',
        actionLabel: 'Send money',
        onAction: _noop,
      ),
    ),
    'Error': (_) => const WmPanel(
      child: WmMessageState(
        icon: Icons.warning_amber_outlined,
        tone: WmTone.warning,
        title: 'We couldn\'t load your account',
        message: 'Check your connection, then try again. Your money is safe.',
        actionLabel: 'Try again',
        onAction: _noop,
      ),
    ),
  }),
];

class _AmountSample extends StatefulWidget {
  const _AmountSample();

  @override
  State<_AmountSample> createState() => _AmountSampleState();
}

class _AmountSampleState extends State<_AmountSample> {
  var _hidden = false;

  @override
  Widget build(BuildContext context) => WmAmountDisplay(
    currency: 'USD',
    amount: '1,240.50',
    label: 'Available balance',
    hidden: _hidden,
    onToggleHidden: () => setState(() => _hidden = !_hidden),
  );
}

class _SegmentSample extends StatefulWidget {
  const _SegmentSample(this.labels);

  final List<String> labels;

  @override
  State<_SegmentSample> createState() => _SegmentSampleState();
}

class _SegmentSampleState extends State<_SegmentSample> {
  var _selected = 0;

  @override
  Widget build(BuildContext context) => WmSegmentedControl(
    options: widget.labels.asMap(),
    selected: _selected,
    onChanged: (index) => setState(() => _selected = index),
  );
}

class _CodeSample extends StatefulWidget {
  const _CodeSample({this.code = '', this.error, this.enabled = true});

  final String code;
  final String? error;
  final bool enabled;

  @override
  State<_CodeSample> createState() => _CodeSampleState();
}

class _CodeSampleState extends State<_CodeSample> {
  late final _controller = TextEditingController(text: widget.code);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => WmCodeInput(
    controller: _controller,
    errorText: widget.error,
    enabled: widget.enabled,
  );
}

class _CameraStandIn extends StatelessWidget {
  const _CameraStandIn();

  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: Color(0xFF1F2937),
    child: Center(
      child: Icon(Icons.badge_outlined, color: Colors.white54, size: 72),
    ),
  );
}
