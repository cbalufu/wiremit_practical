import 'package:material_ui/material_ui.dart';

import 'colors.dart';
import 'dimensions.dart';
import 'typography.dart';

abstract final class WmTheme {
  static final ThemeData light = _build(Brightness.light, WmColors.light);
  static final ThemeData dark = _build(Brightness.dark, WmColors.dark);

  static ThemeData _build(Brightness brightness, WmColors c) {
    TextStyle primary(TextStyle style) => style.copyWith(color: c.textPrimary);

    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: c.background,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: c.primary,
        onPrimary: c.onPrimary,
        secondary: c.primary,
        onSecondary: c.onPrimary,
        error: c.error,
        onError: c.surface,
        surface: c.surface,
        onSurface: c.textPrimary,
        onSurfaceVariant: c.textSecondary,
        outline: c.outline,
        outlineVariant: c.divider,
      ),
      extensions: [c],
      textTheme: TextTheme(
        displaySmall: primary(WmType.display),
        titleLarge: primary(WmType.title),
        titleMedium: primary(WmType.heading),
        bodyLarge: primary(WmType.body),
        bodyMedium: primary(WmType.body),
        bodySmall: WmType.caption.copyWith(color: c.textSecondary),
        labelLarge: primary(WmType.button),
      ),
      appBarTheme: AppBarThemeData(
        backgroundColor: c.background,
        foregroundColor: c.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: primary(WmType.heading),
      ),
      dividerTheme: DividerThemeData(color: c.divider, thickness: 1, space: 1),
      iconTheme: IconThemeData(color: c.textPrimary, size: WmSize.icon),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: c.surfaceMuted,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? c.primary
                : c.textSecondary,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => WmType.caption.copyWith(
            color: states.contains(WidgetState.selected)
                ? c.primary
                : c.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.primary,
        refreshBackgroundColor: c.surface,
      ),
      focusColor: c.primary.withValues(alpha: 0.16),
    );
  }
}
