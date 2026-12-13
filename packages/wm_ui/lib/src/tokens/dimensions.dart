import 'package:flutter/widgets.dart';

/// 4 pt spacing grid.
abstract final class WmSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Horizontal padding for every screen.
  static const double screen = 20;
}

abstract final class WmRadius {
  static const BorderRadius input = BorderRadius.all(Radius.circular(8));
  static const BorderRadius card = BorderRadius.all(Radius.circular(12));
  static const BorderRadius pill = BorderRadius.all(Radius.circular(999));
}

abstract final class WmSize {
  static const double touchTarget = 48;
  static const double button = 52;
  static const double icon = 24;
}

abstract final class WmMotion {
  static const Duration standard = Duration(milliseconds: 200);
  static const Curve curve = Curves.easeOut;

  /// [standard], or no time at all when the person has reduced motion on.
  static Duration of(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : standard;
}
