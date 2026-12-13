import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/components.dart';
import 'package:wm_ui/gallery.dart';
import 'package:wm_ui/tokens.dart';

class WiremitApp extends StatelessWidget {
  const WiremitApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Wiremit',
    theme: WmTheme.light,
    darkTheme: WmTheme.dark,
    home: const _PlaceholderHome(),
  );
}

/// Holds the way into the gallery until the dashboard replaces it.
class _PlaceholderHome extends StatelessWidget {
  const _PlaceholderHome();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(WmSpace.screen),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Wiremit', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: WmSpace.xl),
            WmButton(
              label: 'Component gallery',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const WmGallery()),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
