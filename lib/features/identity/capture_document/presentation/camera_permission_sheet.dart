import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/components.dart';
import 'package:wm_ui/tokens.dart';

/// Says why the camera is needed before the phone asks. True to go ahead.
Future<bool> showCameraPermissionSheet(BuildContext context) async =>
    await showModalBottomSheet<bool>(
      context: context,
      // Lets large text use the whole height.
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.wmColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (_) => const _CameraPermissionSheet(),
    ) ??
    false;

class _CameraPermissionSheet extends StatelessWidget {
  const _CameraPermissionSheet();

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(WmSpace.screen),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.photo_camera_outlined, color: c.primary),
            const SizedBox(height: WmSpace.md),
            Semantics(
              header: true,
              child: Text(
                'Use your camera',
                style: WmType.title.copyWith(color: c.textPrimary),
              ),
            ),
            const SizedBox(height: WmSpace.sm),
            Text(
              'We need your camera to photograph your document and take a '
              'quick selfie. Your photos are only used to verify your '
              'identity.',
              style: WmType.body.copyWith(color: c.textSecondary),
            ),
            const SizedBox(height: WmSpace.xl),
            WmButton(
              label: 'Continue',
              onPressed: () => Navigator.pop(context, true),
            ),
            const SizedBox(height: WmSpace.sm),
            WmButton(
              label: 'Not now',
              variant: WmButtonVariant.text,
              onPressed: () => Navigator.pop(context, false),
            ),
          ],
        ),
      ),
    );
  }
}
