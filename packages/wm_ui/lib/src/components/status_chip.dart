import 'package:material_ui/material_ui.dart';

import '../../tokens.dart';

enum WmTone { success, warning, error, neutral }

/// A short status. The label carries the meaning; colour only supports it.
class WmStatusChip extends StatelessWidget {
  const WmStatusChip({super.key, required this.label, required this.tone});

  const WmStatusChip.paid({super.key}) : label = 'Paid', tone = WmTone.success;

  const WmStatusChip.active({super.key})
    : label = 'Active',
      tone = WmTone.success;

  const WmStatusChip.pending({super.key})
    : label = 'Pending',
      tone = WmTone.warning;

  const WmStatusChip.failed({super.key})
    : label = 'Failed',
      tone = WmTone.error;

  const WmStatusChip.cancelled({super.key})
    : label = 'Cancelled',
      tone = WmTone.neutral;

  final String label;
  final WmTone tone;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final (foreground, background) = switch (tone) {
      WmTone.success => (c.success, c.successSoft),
      WmTone.warning => (c.warning, c.warningSoft),
      WmTone.error => (c.error, c.errorSoft),
      WmTone.neutral => (c.textSecondary, c.surfaceMuted),
    };

    return DecoratedBox(
      decoration: BoxDecoration(color: background, borderRadius: WmRadius.pill),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: WmSpace.sm,
          vertical: WmSpace.xs / 2,
        ),
        child: Text(
          label,
          style: WmType.caption.copyWith(
            color: foreground,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
