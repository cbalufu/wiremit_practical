import 'package:material_ui/material_ui.dart';

import '../../tokens.dart';
import 'button.dart';
import 'status_chip.dart';

/// Stands in for content that is empty, offline or failed to load.
class WmMessageState extends StatelessWidget {
  const WmMessageState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.tone = WmTone.neutral,
    this.actionLabel,
    this.onAction,
  }) : assert((actionLabel == null) == (onAction == null));

  final IconData icon;
  final String title;
  final String message;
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

    return Padding(
      padding: const EdgeInsets.all(WmSpace.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: background,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: accent),
          ),
          const SizedBox(height: WmSpace.lg),
          Text(
            title,
            textAlign: TextAlign.center,
            style: WmType.heading.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: WmSpace.xs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: WmType.body.copyWith(color: c.textSecondary),
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: WmSpace.lg),
            WmButton(
              label: actionLabel!,
              onPressed: onAction,
              variant: WmButtonVariant.secondary,
              expand: false,
            ),
          ],
        ],
      ),
    );
  }
}
