import 'package:material_ui/material_ui.dart';

import '../../tokens.dart';

/// A large amount with an optional button to hide it.
///
/// [amount] is already formatted, such as "1,240.50". When [hidden], neither
/// the screen nor a screen reader gives the amount away.
class WmAmountDisplay extends StatelessWidget {
  const WmAmountDisplay({
    super.key,
    required this.currency,
    required this.amount,
    this.label,
    this.hidden = false,
    this.onToggleHidden,
  });

  final String currency;
  final String amount;
  final String? label;
  final bool hidden;
  final VoidCallback? onToggleHidden;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final spoken = hidden ? 'Hidden' : '$currency $amount';

    return Row(
      children: [
        Expanded(
          child: Semantics(
            label: label == null ? spoken : '$label, $spoken',
            excludeSemantics: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (label != null)
                  Text(
                    label!,
                    style: WmType.caption.copyWith(color: c.textSecondary),
                  ),
                // Amounts must stay on one line, so they shrink to fit.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    '$currency ${hidden ? '••••••' : amount}',
                    maxLines: 1,
                    style: WmType.display.copyWith(color: c.textPrimary),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (onToggleHidden != null)
          IconButton(
            onPressed: onToggleHidden,
            constraints: const BoxConstraints(
              minWidth: WmSize.touchTarget,
              minHeight: WmSize.touchTarget,
            ),
            tooltip: hidden ? 'Show amount' : 'Hide amount',
            color: c.textSecondary,
            icon: Icon(
              hidden
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
            ),
          ),
      ],
    );
  }
}
