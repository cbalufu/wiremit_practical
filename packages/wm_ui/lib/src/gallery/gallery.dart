import 'package:material_ui/material_ui.dart';

import '../../components.dart';
import '../../tokens.dart';
import 'samples.dart';

/// Lists the components. Each opens on its own page, and the theme and text
/// size chosen here carry over to every page.
class WmGallery extends StatefulWidget {
  const WmGallery({super.key});

  @override
  State<WmGallery> createState() => _WmGalleryState();
}

class _WmGalleryState extends State<WmGallery> {
  final _settings = ValueNotifier<GallerySettings?>(null);

  @override
  void dispose() {
    _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _GalleryScaffold(
    title: 'Components',
    settings: _settings,
    children: [
      for (final sample in gallerySamples)
        Builder(
          builder: (context) => ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(sample.title),
            trailing: Icon(
              Icons.chevron_right,
              color: context.wmColors.textSecondary,
            ),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    WmGalleryPage(sample: sample, settings: _settings),
              ),
            ),
          ),
        ),
    ],
  );
}

/// The theme and text size the gallery is previewing.
@immutable
class GallerySettings {
  const GallerySettings({required this.dark, required this.largeText});

  final bool dark;
  final bool largeText;
}

/// One component in each of its states.
class WmGalleryPage extends StatelessWidget {
  const WmGalleryPage({
    super.key,
    required this.sample,
    required this.settings,
  });

  final GallerySample sample;
  final ValueNotifier<GallerySettings?> settings;

  @override
  Widget build(BuildContext context) => _GalleryScaffold(
    title: sample.title,
    settings: settings,
    children: [
      for (final MapEntry(key: name, value: build) in sample.states.entries)
        Padding(
          padding: const EdgeInsets.only(bottom: WmSpace.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Builder(
                builder: (context) =>
                    Text(name, style: Theme.of(context).textTheme.bodySmall),
              ),
              const SizedBox(height: WmSpace.sm),
              Builder(builder: build),
            ],
          ),
        ),
    ],
  );
}

class _GalleryScaffold extends StatelessWidget {
  const _GalleryScaffold({
    required this.title,
    required this.settings,
    required this.children,
  });

  final String title;

  /// Null until the person changes something, meaning "same as the app".
  final ValueNotifier<GallerySettings?> settings;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: settings,
    builder: (context, chosen, _) {
      final media = MediaQuery.of(context);
      final current =
          chosen ??
          GallerySettings(
            dark: Theme.of(context).brightness == Brightness.dark,
            largeText: media.textScaler.scale(10) >= 20,
          );

      return Theme(
        data: current.dark ? WmTheme.dark : WmTheme.light,
        child: MediaQuery(
          data: chosen == null
              ? media
              : media.copyWith(
                  textScaler: TextScaler.linear(chosen.largeText ? 2 : 1),
                ),
          child: Scaffold(
            appBar: AppBar(title: Text(title)),
            body: ListView(
              padding: const EdgeInsets.all(WmSpace.screen),
              children: [
                WmSegmentedControl(
                  options: const {false: 'Light', true: 'Dark'},
                  selected: current.dark,
                  onChanged: (dark) => settings.value = GallerySettings(
                    dark: dark,
                    largeText: current.largeText,
                  ),
                ),
                const SizedBox(height: WmSpace.sm),
                WmSegmentedControl(
                  options: const {false: '100% text', true: '200% text'},
                  selected: current.largeText,
                  onChanged: (large) => settings.value = GallerySettings(
                    dark: current.dark,
                    largeText: large,
                  ),
                ),
                const SizedBox(height: WmSpace.xl),
                ...children,
              ],
            ),
          ),
        ),
      );
    },
  );
}
