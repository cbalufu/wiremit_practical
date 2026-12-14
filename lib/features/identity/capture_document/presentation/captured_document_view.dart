import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/tokens.dart';

import '../domain/document.dart';
import 'document_wording.dart';

/// The photo or file, for the person to check before going on.
class CapturedDocumentView extends StatelessWidget {
  const CapturedDocumentView({super.key, required this.document});

  final CapturedDocument document;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final fileName = document.fileName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(
            fileName == null
                ? 'Is this photo clear?'
                : 'Is this the right file?',
            style: WmType.title.copyWith(color: c.textPrimary),
          ),
        ),
        const SizedBox(height: WmSpace.xs),
        Text(
          'Check that you can read every word and see all 4 corners.',
          style: WmType.body.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: WmSpace.lg),
        ClipRRect(
          borderRadius: WmRadius.card,
          child: ColoredBox(
            color: c.surfaceMuted,
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: document.format == DocumentFormat.pdf
                  ? const _FileIcon(Icons.picture_as_pdf_outlined)
                  : Image.memory(
                      document.bytes,
                      // A photo fills the frame as the preview did. A file
                      // shows whole, since it was never framed.
                      fit: fileName == null ? BoxFit.cover : BoxFit.contain,
                      // Plenty for this width, and far less memory than a
                      // full-size photo.
                      cacheWidth: 1080,
                      semanticLabel: 'Preview of your document',
                      errorBuilder: (_, _, _) =>
                          const _FileIcon(Icons.broken_image_outlined),
                    ),
            ),
          ),
        ),
        const SizedBox(height: WmSpace.md),
        Text(
          document.type.subject,
          style: WmType.heading.copyWith(color: c.textPrimary),
        ),
        Text(
          fileName ?? 'Taken with your camera',
          style: WmType.caption.copyWith(color: c.textSecondary),
        ),
      ],
    );
  }
}

class _FileIcon extends StatelessWidget {
  const _FileIcon(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) => Center(
    child: Icon(icon, size: 56, color: context.wmColors.textSecondary),
  );
}
