import 'package:material_ui/material_ui.dart';

/// Every colour in the app, carried on [ThemeData] as an extension.
///
/// The light primary is a deeper cut of Wiremit's #4DB34A, which only reaches
/// 2.7:1 under white text. Dark mode keeps the brand green with dark text.
@immutable
class WmColors extends ThemeExtension<WmColors> {
  const WmColors({
    required this.primary,
    required this.primaryPressed,
    required this.onPrimary,
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.textPrimary,
    required this.textSecondary,
    required this.divider,
    required this.outline,
    required this.disabled,
    required this.onDisabled,
    required this.success,
    required this.successSoft,
    required this.warning,
    required this.warningSoft,
    required this.error,
    required this.errorSoft,
    required this.cardArt,
    required this.onCardArt,
  });

  static const WmColors light = WmColors(
    primary: Color(0xFF2E7A2B),
    primaryPressed: Color(0xFF256B23),
    onPrimary: Color(0xFFFFFFFF),
    background: Color(0xFFF7F8FA),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFEEF1F5),
    textPrimary: Color(0xFF111827),
    textSecondary: Color(0xFF4B5563),
    divider: Color(0xFFD1D5DB),
    outline: Color(0xFF4B5563),
    disabled: Color(0xFFE5E7EB),
    onDisabled: Color(0xFF4B5563),
    success: Color(0xFF0F7A4F),
    successSoft: Color(0xFFE2F4EA),
    warning: Color(0xFF8A5300),
    warningSoft: Color(0xFFFFF1D6),
    error: Color(0xFFB42318),
    errorSoft: Color(0xFFFDECEA),
    cardArt: Color(0xFF151B2B),
    onCardArt: Color(0xFFFFFFFF),
  );

  static const WmColors dark = WmColors(
    primary: Color(0xFF4DB34A),
    primaryPressed: Color(0xFF5CC159),
    onPrimary: Color(0xFF0B0F19),
    background: Color(0xFF0B0F19),
    surface: Color(0xFF141A27),
    surfaceMuted: Color(0xFF1C2333),
    textPrimary: Color(0xFFF3F4F6),
    textSecondary: Color(0xFFA7B0C0),
    divider: Color(0xFF2E3646),
    outline: Color(0xFFA7B0C0),
    disabled: Color(0xFF232A3A),
    onDisabled: Color(0xFFA7B0C0),
    success: Color(0xFF6FD3A3),
    successSoft: Color(0xFF12301F),
    warning: Color(0xFFF5C26B),
    warningSoft: Color(0xFF3A2A0E),
    error: Color(0xFFFF9A8F),
    errorSoft: Color(0xFF3A1A1A),
    cardArt: Color(0xFF000000),
    onCardArt: Color(0xFFFFFFFF),
  );

  /// Primary actions, progress and focus.
  final Color primary;

  final Color primaryPressed;
  final Color onPrimary;

  /// Behind every screen.
  final Color background;

  /// Cards and sheets.
  final Color surface;

  /// Chips, tracks and avatars.
  final Color surfaceMuted;

  final Color textPrimary;
  final Color textSecondary;

  /// Decorative lines only: too faint to mark a control's edge.
  final Color divider;

  /// Edges of inputs and controls. At least 3:1 on every surface.
  final Color outline;

  final Color disabled;
  final Color onDisabled;
  final Color success;
  final Color successSoft;
  final Color warning;
  final Color warningSoft;
  final Color error;
  final Color errorSoft;

  /// The face of the Wiremit card.
  final Color cardArt;

  final Color onCardArt;

  @override
  WmColors copyWith({
    Color? primary,
    Color? primaryPressed,
    Color? onPrimary,
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? textPrimary,
    Color? textSecondary,
    Color? divider,
    Color? outline,
    Color? disabled,
    Color? onDisabled,
    Color? success,
    Color? successSoft,
    Color? warning,
    Color? warningSoft,
    Color? error,
    Color? errorSoft,
    Color? cardArt,
    Color? onCardArt,
  }) => WmColors(
    primary: primary ?? this.primary,
    primaryPressed: primaryPressed ?? this.primaryPressed,
    onPrimary: onPrimary ?? this.onPrimary,
    background: background ?? this.background,
    surface: surface ?? this.surface,
    surfaceMuted: surfaceMuted ?? this.surfaceMuted,
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    divider: divider ?? this.divider,
    outline: outline ?? this.outline,
    disabled: disabled ?? this.disabled,
    onDisabled: onDisabled ?? this.onDisabled,
    success: success ?? this.success,
    successSoft: successSoft ?? this.successSoft,
    warning: warning ?? this.warning,
    warningSoft: warningSoft ?? this.warningSoft,
    error: error ?? this.error,
    errorSoft: errorSoft ?? this.errorSoft,
    cardArt: cardArt ?? this.cardArt,
    onCardArt: onCardArt ?? this.onCardArt,
  );

  @override
  WmColors lerp(WmColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return WmColors(
      primary: mix(primary, other.primary),
      primaryPressed: mix(primaryPressed, other.primaryPressed),
      onPrimary: mix(onPrimary, other.onPrimary),
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      surfaceMuted: mix(surfaceMuted, other.surfaceMuted),
      textPrimary: mix(textPrimary, other.textPrimary),
      textSecondary: mix(textSecondary, other.textSecondary),
      divider: mix(divider, other.divider),
      outline: mix(outline, other.outline),
      disabled: mix(disabled, other.disabled),
      onDisabled: mix(onDisabled, other.onDisabled),
      success: mix(success, other.success),
      successSoft: mix(successSoft, other.successSoft),
      warning: mix(warning, other.warning),
      warningSoft: mix(warningSoft, other.warningSoft),
      error: mix(error, other.error),
      errorSoft: mix(errorSoft, other.errorSoft),
      cardArt: mix(cardArt, other.cardArt),
      onCardArt: mix(onCardArt, other.onCardArt),
    );
  }
}

extension WmColorsContext on BuildContext {
  WmColors get wmColors => Theme.of(this).extension<WmColors>()!;
}
