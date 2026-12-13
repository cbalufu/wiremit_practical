import 'package:flutter/widgets.dart';

/// The type scale, in bundled Poppins. Colour comes from the theme.
abstract final class WmType {
  static const String _family = 'Poppins';
  static const String _package = 'wm_ui';

  /// Amounts and balances. Tabular figures stop digits shifting.
  static const TextStyle display = TextStyle(
    fontFamily: _family,
    package: _package,
    fontSize: 32,
    height: 40 / 32,
    letterSpacing: 0,
    fontWeight: FontWeight.w600,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// Screen titles and liveness prompts.
  static const TextStyle title = TextStyle(
    fontFamily: _family,
    package: _package,
    fontSize: 22,
    height: 28 / 22,
    letterSpacing: 0,
    fontWeight: FontWeight.w600,
  );

  /// Section headings and the app bar.
  static const TextStyle heading = TextStyle(
    fontFamily: _family,
    package: _package,
    fontSize: 17,
    height: 24 / 17,
    letterSpacing: 0,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle body = TextStyle(
    fontFamily: _family,
    package: _package,
    fontSize: 15,
    height: 22 / 15,
    letterSpacing: 0,
    fontWeight: FontWeight.w400,
  );

  /// Hints, labels and metadata.
  static const TextStyle caption = TextStyle(
    fontFamily: _family,
    package: _package,
    fontSize: 13,
    height: 18 / 13,
    letterSpacing: 0,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle button = TextStyle(
    fontFamily: _family,
    package: _package,
    fontSize: 15,
    height: 20 / 15,
    letterSpacing: 0,
    fontWeight: FontWeight.w600,
  );
}
