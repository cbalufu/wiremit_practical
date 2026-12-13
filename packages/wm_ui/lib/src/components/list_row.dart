import 'package:material_ui/material_ui.dart';

import '../../tokens.dart';

/// One line of activity: who, when, how much and how it went.
///
/// At large text sizes the amount and status move under the title.
class WmListRow extends StatelessWidget {
  const WmListRow({
    super.key,
    required this.initials,
    required this.title,
    required this.subtitle,
    this.amount,
    this.status,
    this.onTap,
  });

  final String initials;
  final String title;
  final String subtitle;
  final String? amount;

  /// Usually a `WmStatusChip`.
  final Widget? status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final stacked = MediaQuery.textScalerOf(context).scale(15) > 15 * 1.3;

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          maxLines: stacked ? null : 1,
          overflow: stacked ? null : TextOverflow.ellipsis,
          style: WmType.body.copyWith(color: c.textPrimary),
        ),
        Text(subtitle, style: WmType.caption.copyWith(color: c.textSecondary)),
      ],
    );
    final amountText = amount == null
        ? null
        : Text(
            amount!,
            style: WmType.body.copyWith(
              color: c.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          );

    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: WmSpace.lg,
              vertical: WmSpace.md,
            ),
            child: Row(
              children: [
                ExcludeSemantics(child: _Avatar(initials)),
                const SizedBox(width: WmSpace.md),
                Expanded(
                  child: stacked
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            text,
                            const SizedBox(height: WmSpace.xs),
                            Wrap(
                              spacing: WmSpace.sm,
                              runSpacing: WmSpace.xs,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [?amountText, ?status],
                            ),
                          ],
                        )
                      : text,
                ),
                if (!stacked) ...[
                  const SizedBox(width: WmSpace.sm),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [?amountText, ?status],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar(this.initials);

  final String initials;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: c.surfaceMuted, shape: BoxShape.circle),
      child: Text(
        initials,
        textScaler: TextScaler.noScaling,
        style: WmType.caption.copyWith(
          color: c.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
