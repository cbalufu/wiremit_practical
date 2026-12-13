import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:wm_ui/tokens.dart';

double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}

void main() {
  for (final (theme, c) in [
    ('light', WmColors.light),
    ('dark', WmColors.dark),
  ]) {
    final text = {
      'textPrimary on background': (c.textPrimary, c.background),
      'textPrimary on surface': (c.textPrimary, c.surface),
      'textPrimary on surfaceMuted': (c.textPrimary, c.surfaceMuted),
      'textPrimary on successSoft': (c.textPrimary, c.successSoft),
      'textPrimary on warningSoft': (c.textPrimary, c.warningSoft),
      'textPrimary on errorSoft': (c.textPrimary, c.errorSoft),
      'textSecondary on background': (c.textSecondary, c.background),
      'textSecondary on surface': (c.textSecondary, c.surface),
      'textSecondary on surfaceMuted': (c.textSecondary, c.surfaceMuted),
      'onPrimary on primary': (c.onPrimary, c.primary),
      'onPrimary on primaryPressed': (c.onPrimary, c.primaryPressed),
      'primary on background': (c.primary, c.background),
      'primary on surface': (c.primary, c.surface),
      'onDisabled on disabled': (c.onDisabled, c.disabled),
      'success on successSoft': (c.success, c.successSoft),
      'warning on warningSoft': (c.warning, c.warningSoft),
      'error on errorSoft': (c.error, c.errorSoft),
      'error on background': (c.error, c.background),
      'onCardArt on cardArt': (c.onCardArt, c.cardArt),
    };
    for (final MapEntry(key: name, value: (fg, bg)) in text.entries) {
      test('$theme: $name is at least 4.5:1', () {
        expect(contrast(fg, bg), greaterThanOrEqualTo(4.5));
      });
    }

    final controls = {
      'outline on background': (c.outline, c.background),
      'outline on surface': (c.outline, c.surface),
      'primary on surfaceMuted': (c.primary, c.surfaceMuted),
    };
    for (final MapEntry(key: name, value: (fg, bg)) in controls.entries) {
      test('$theme: $name is at least 3:1', () {
        expect(contrast(fg, bg), greaterThanOrEqualTo(3));
      });
    }
  }
}
