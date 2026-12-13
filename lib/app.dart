import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/tokens.dart';

import 'core/settings/theme_mode_setting.dart';
import 'home_shell.dart';

class WiremitApp extends ConsumerWidget {
  const WiremitApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
    title: 'Wiremit',
    theme: WmTheme.light,
    darkTheme: WmTheme.dark,
    themeMode: ref.watch(themeModeProvider),
    home: const HomeShell(),
  );
}
