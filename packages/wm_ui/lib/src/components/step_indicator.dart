import 'package:material_ui/material_ui.dart';

import '../../tokens.dart';

/// "Step 2 of 3", with a bar for each step and an optional name.
class WmStepIndicator extends StatelessWidget {
  const WmStepIndicator({
    super.key,
    required this.current,
    required this.total,
    this.label,
  }) : assert(current >= 1 && current <= total);

  /// The step the person is on, counting from 1.
  final int current;
  final int total;

  /// What this step is, such as "Identity document".
  final String? label;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            for (var step = 1; step <= total; step++) ...[
              if (step > 1) const SizedBox(width: WmSpace.xs),
              Expanded(
                child: AnimatedContainer(
                  duration: WmMotion.of(context),
                  curve: WmMotion.curve,
                  height: 4,
                  decoration: BoxDecoration(
                    color: step <= current ? c.primary : c.divider,
                    borderRadius: WmRadius.pill,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: WmSpace.sm),
        Text(
          'Step $current of $total${label == null ? '' : ': $label'}',
          style: WmType.caption.copyWith(color: c.textSecondary),
        ),
      ],
    );
  }
}
