import 'package:material_ui/material_ui.dart';

import '../../tokens.dart';

enum WmButtonVariant { primary, secondary, text }

/// A pill button, at least 52 high, that grows with the person's text size.
///
/// A null [onPressed] disables it. While [loading] it ignores taps and tells
/// screen readers it is busy.
class WmButton extends StatelessWidget {
  const WmButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = WmButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final WmButtonVariant variant;
  final IconData? icon;
  final bool loading;

  /// Fill the available width.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final filled = variant == WmButtonVariant.primary;
    final enabledText = switch (variant) {
      WmButtonVariant.primary => c.onPrimary,
      WmButtonVariant.secondary => c.textPrimary,
      WmButtonVariant.text => c.primary,
    };

    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        Size(expand ? double.infinity : WmSize.touchTarget, WmSize.button),
      ),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: WmSpace.xl, vertical: WmSpace.md),
      ),
      shape: const WidgetStatePropertyAll(StadiumBorder()),
      elevation: const WidgetStatePropertyAll(0),
      textStyle: const WidgetStatePropertyAll(WmType.button),
      animationDuration: WmMotion.of(context),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (loading) return enabledText;
        return states.contains(WidgetState.disabled)
            ? c.onDisabled
            : enabledText;
      }),
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (!filled) return Colors.transparent;
        if (loading) return c.primary;
        if (states.contains(WidgetState.disabled)) return c.disabled;
        if (states.contains(WidgetState.pressed)) return c.primaryPressed;
        return c.primary;
      }),
      overlayColor: WidgetStatePropertyAll(enabledText.withValues(alpha: 0.1)),
      side: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.focused)) {
          return BorderSide(color: c.textPrimary, width: 2);
        }
        if (variant != WmButtonVariant.secondary) return BorderSide.none;
        return BorderSide(
          color: states.contains(WidgetState.disabled) && !loading
              ? c.divider
              : c.outline,
        );
      }),
    );

    return Semantics(
      value: loading ? 'In progress' : null,
      child: TextButton(
        onPressed: loading ? null : onPressed,
        style: style,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (loading) ...[
              SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: enabledText,
                ),
              ),
              const SizedBox(width: WmSpace.sm),
            ] else if (icon != null) ...[
              Icon(icon, size: 20),
              const SizedBox(width: WmSpace.sm),
            ],
            Flexible(child: Text(label, textAlign: TextAlign.center)),
          ],
        ),
      ),
    );
  }
}
