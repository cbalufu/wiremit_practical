import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../storage/secure_store.dart';

/// Light, dark or the same as the phone, remembered between launches.
class ThemeModeSetting extends Notifier<ThemeMode> {
  static const _key = 'theme_mode';

  @override
  ThemeMode build() =>
      ThemeMode.values.asNameMap()[ref.watch(secureStoreProvider).read(_key)] ??
      ThemeMode.system;

  void select(ThemeMode mode) {
    state = mode;
    unawaited(ref.read(secureStoreProvider).write(_key, mode.name));
  }
}

final themeModeProvider = NotifierProvider<ThemeModeSetting, ThemeMode>(
  ThemeModeSetting.new,
);
