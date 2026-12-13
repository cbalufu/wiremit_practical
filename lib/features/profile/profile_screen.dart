import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/components.dart';
import 'package:wm_ui/gallery.dart';
import 'package:wm_ui/tokens.dart';

import '../../core/settings/theme_mode_setting.dart';
import 'debug_switches.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key, required this.onReload});

  /// Starts the home screen again from nothing. Debug builds only.
  final VoidCallback onReload;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(WmSpace.screen),
      children: [
        Semantics(header: true, child: Text('Profile', style: text.titleLarge)),
        const SizedBox(height: WmSpace.xl),
        Text('Appearance', style: text.titleMedium),
        const SizedBox(height: WmSpace.sm),
        WmSegmentedControl(
          options: const {
            ThemeMode.system: 'System',
            ThemeMode.light: 'Light',
            ThemeMode.dark: 'Dark',
          },
          selected: ref.watch(themeModeProvider),
          onChanged: ref.read(themeModeProvider.notifier).select,
        ),
        const SizedBox(height: WmSpace.xl),
        WmPanel(
          child: ListTile(
            title: const Text('Component gallery'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => const WmGallery())),
          ),
        ),
        if (kDebugMode) ...[
          const SizedBox(height: WmSpace.xl),
          DebugSwitches(onReload: onReload),
        ],
      ],
    );
  }
}
