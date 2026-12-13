import 'package:material_ui/material_ui.dart';

import '../../components.dart';
import '../../tokens.dart';

/// A component and the states worth looking at, by name.
class GallerySample {
  const GallerySample(this.title, this.states);

  final String title;
  final Map<String, WidgetBuilder> states;
}

final List<GallerySample> gallerySamples = [
  GallerySample('Type scale', {
    'Display': (_) => const Text('USD 1,240.50', style: WmType.display),
    'Title': (_) => const Text('Confirm it\'s you', style: WmType.title),
    'Heading': (_) => const Text('Recent activity', style: WmType.heading),
    'Body': (_) =>
        const Text('Your money is safe with us.', style: WmType.body),
    'Caption': (_) => const Text('Updated 08:12', style: WmType.caption),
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
