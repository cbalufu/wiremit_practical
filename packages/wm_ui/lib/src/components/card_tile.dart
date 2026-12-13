import 'package:material_ui/material_ui.dart';

import '../../tokens.dart';

/// A card in one line: a small card face, its name, last four and status.
class WmCardTile extends StatelessWidget {
  const WmCardTile({
    super.key,
    required this.name,
    required this.last4,
    this.status,
    this.onTap,
  });

  final String name;
  final String last4;

  /// Usually a `WmStatusChip`.
  final Widget? status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;

    return Material(
      color: c.surface,
      borderRadius: WmRadius.card,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.all(WmSpace.lg),
            child: Row(
              children: [
                const _CardFace(),
                const SizedBox(width: WmSpace.md),
                Expanded(
                  // Status drops below the name when they can't share a line.
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: WmSpace.sm,
                    runSpacing: WmSpace.xs,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            name,
                            style: WmType.body.copyWith(color: c.textPrimary),
                          ),
                          Text(
                            '•••• $last4',
                            semanticsLabel:
                                'Ending in ${last4.split('').join(' ')}',
                            style: WmType.caption.copyWith(
                              color: c.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      ?status,
                    ],
                  ),
                ),
                if (onTap != null) ...[
                  const SizedBox(width: WmSpace.xs),
                  Icon(Icons.chevron_right, color: c.textSecondary),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CardFace extends StatelessWidget {
  const _CardFace();

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    return Container(
      width: 48,
      height: 32,
      padding: const EdgeInsets.all(6),
      alignment: Alignment.bottomRight,
      decoration: BoxDecoration(
        color: c.cardArt,
        border: Border.all(color: c.divider),
        borderRadius: const BorderRadius.all(Radius.circular(6)),
      ),
      child: Container(
        width: 12,
        height: 4,
        decoration: BoxDecoration(
          color: c.onCardArt,
          borderRadius: WmRadius.pill,
        ),
      ),
    );
  }
}
