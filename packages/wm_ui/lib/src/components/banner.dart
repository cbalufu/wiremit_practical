import 'package:material_ui/material_ui.dart';

import '../../tokens.dart';
import 'status_chip.dart';

/// A message about the account, with an optional action.
class WmBanner extends StatelessWidget {
  const WmBanner({
    super.key,
    required this.message,
    required this.icon,
    this.tone = WmTone.warning,
    this.actionLabel,
    this.onAction,
  }) : assert((actionLabel == null) == (onAction == null));

  final String message;
  final IconData icon;
  final WmTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final (accent, background) = switch (tone) {
      WmTone.success => (c.success, c.successSoft),
      WmTone.warning => (c.warning, c.warningSoft),
      WmTone.error => (c.error, c.errorSoft),
      WmTone.neutral => (c.textSecondary, c.surfaceMuted),
    };

    return DecoratedBox(
      decoration: BoxDecoration(color: background, borderRadius: WmRadius.card),
      child: Padding(
        padding: const EdgeInsets.all(WmSpace.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: accent),
            const SizedBox(width: WmSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message,
                    style: WmType.body.copyWith(color: c.textPrimary),
                  ),
                  if (actionLabel != null)
                    TextButton(
                      onPressed: onAction,
                      style: TextButton.styleFrom(
                        foregroundColor: c.textPrimary,
                        minimumSize: const Size(
                          WmSize.touchTarget,
                          WmSize.touchTarget,
                        ),
                        padding: EdgeInsets.zero,
                        textStyle: WmType.button.copyWith(
                          decoration: TextDecoration.underline,
                        ),
                      ),
                      child: Text(actionLabel!),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
