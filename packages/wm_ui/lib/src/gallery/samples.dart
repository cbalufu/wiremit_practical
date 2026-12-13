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
  GallerySample('Segmented control', {
    'Two options': (_) => const _SegmentSample(['Light', 'Dark']),
    'Three options': (_) =>
        const _SegmentSample(['Passport', 'National ID', 'Licence']),
  }),
];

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
