import 'package:material_ui/material_ui.dart';

import '../../tokens.dart';

/// Picks one of a few options. Use for two to four short labels.
///
/// The options stack when large text would otherwise split a label.
class WmSegmentedControl<T> extends StatelessWidget {
  const WmSegmentedControl({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  /// Labels by value, in display order.
  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;

    final segments = [
      for (final MapEntry(key: value, value: label) in options.entries)
        _Segment(
          label: label,
          selected: value == selected,
          onTap: () => onChanged(value),
        ),
    ];

    return Material(
      color: c.surfaceMuted,
      borderRadius: const BorderRadius.all(Radius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.all(WmSpace.xs),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth / options.length;
            if (options.values.any((label) => !_fits(context, label, width))) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: segments,
              );
            }
            return Row(
              children: [
                for (final segment in segments) Expanded(child: segment),
              ],
            );
          },
        ),
      ),
    );
  }

  bool _fits(BuildContext context, String label, double width) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: _Segment.selectedStyle),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final fits = painter.width + _Segment.horizontalInset <= width;
    painter.dispose();
    return fits;
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  static final TextStyle selectedStyle = WmType.caption.copyWith(
    fontWeight: FontWeight.w600,
  );
  static const double _borderWidth = 1.5;

  /// Padding and border on both sides of the label.
  static const double horizontalInset = 2 * (WmSpace.xs + _borderWidth);

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    const radius = BorderRadius.all(Radius.circular(24));

    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: AnimatedContainer(
          duration: WmMotion.of(context),
          curve: WmMotion.curve,
          constraints: const BoxConstraints(minHeight: WmSize.touchTarget),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(
            horizontal: WmSpace.xs,
            vertical: WmSpace.sm,
          ),
          decoration: BoxDecoration(
            color: selected ? c.surface : c.surface.withValues(alpha: 0),
            borderRadius: radius,
            // The fill alone is too subtle to show which one is selected.
            border: Border.all(
              color: selected ? c.primary : c.primary.withValues(alpha: 0),
              width: _borderWidth,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: selectedStyle.copyWith(
              color: selected ? c.textPrimary : c.textSecondary,
              fontWeight: selected ? null : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
