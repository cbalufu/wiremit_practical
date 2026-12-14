import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/tokens.dart';

import 'capture_document_state.dart';

/// The shutter, with the upload option beside it.
class CaptureControls extends StatelessWidget {
  const CaptureControls({
    super.key,
    required this.stage,
    required this.onTakePhoto,
    required this.onUpload,
  });

  final CaptureStage stage;
  final VoidCallback onTakePhoto;
  final VoidCallback onUpload;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final stage = this.stage;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: stage is Uploading ? null : onUpload,
                  style: TextButton.styleFrom(
                    foregroundColor: c.textPrimary,
                    disabledForegroundColor: c.onDisabled,
                    alignment: Alignment.centerLeft,
                    minimumSize: const Size(
                      WmSize.touchTarget,
                      WmSize.touchTarget,
                    ),
                    padding: EdgeInsets.zero,
                    textStyle: WmType.button.copyWith(
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  child: const Text('Upload a file'),
                ),
              ),
            ),
            _Shutter(
              onPressed: stage is Scanning && stage.canTakePhoto
                  ? onTakePhoto
                  : null,
            ),
            const Spacer(),
          ],
        ),
        const SizedBox(height: WmSpace.md),
        Text(
          'JPG, PNG or PDF, up to 5 MB',
          textAlign: TextAlign.center,
          style: WmType.caption.copyWith(color: c.textSecondary),
        ),
      ],
    );
  }
}

class _Shutter extends StatelessWidget {
  const _Shutter({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final enabled = onPressed != null;

    return Semantics(
      button: true,
      enabled: enabled,
      label: 'Take photo',
      child: Material(
        shape: CircleBorder(
          side: BorderSide(
            color: enabled ? c.textPrimary : c.divider,
            width: 3,
          ),
        ),
        color: c.background,
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: Padding(
            padding: const EdgeInsets.all(7),
            child: AnimatedContainer(
              duration: WmMotion.of(context),
              curve: WmMotion.curve,
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: enabled ? c.primary : c.disabled,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What makes a good photo.
class CaptureTips extends StatelessWidget {
  const CaptureTips({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: WmSpace.sm,
      runSpacing: WmSpace.sm,
      children: [
        for (final tip in ['No glare', 'Flat surface', 'In focus'])
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: c.divider),
              borderRadius: WmRadius.pill,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: WmSpace.md,
                vertical: WmSpace.xs,
              ),
              child: Text(
                tip,
                style: WmType.caption.copyWith(color: c.textPrimary),
              ),
            ),
          ),
      ],
    );
  }
}
