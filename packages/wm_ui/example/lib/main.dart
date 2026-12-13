import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/gallery.dart';
import 'package:wm_ui/tokens.dart';

void main() => runApp(const GalleryApp());

class GalleryApp extends StatelessWidget {
  const GalleryApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'wm_ui gallery',
    theme: WmTheme.light,
    darkTheme: WmTheme.dark,
    home: const WmGallery(),
  );
}
