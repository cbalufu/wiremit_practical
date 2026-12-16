import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/components.dart';

import '../../../../core/camera/camera_off_reason.dart';

/// Takes the camera's place and offers the way to turn it on.
class CameraOffPanel extends StatelessWidget {
  const CameraOffPanel({
    super.key,
    required this.reason,
    required this.onAllow,
    required this.onOpenSettings,
    required this.onRetry,
  });

  final CameraOffReason reason;
  final VoidCallback onAllow;
  final VoidCallback onOpenSettings;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final (title, message, label, action) = switch (reason) {
      CameraOffReason.notAsked => (
        'Your camera is off',
        'Turn it on to photograph your document, or upload a file instead.',
        'Allow camera',
        onAllow,
      ),
      CameraOffReason.denied => (
        'We can\'t use your camera yet',
        'You said no, and that\'s fine. You can allow it now, or upload a '
            'file instead.',
        'Allow camera',
        onAllow,
      ),
      CameraOffReason.blocked => (
        'Camera access is turned off',
        'To take a photo, allow the camera for Wiremit in your phone\'s '
            'settings. You can also upload a file.',
        'Open settings',
        onOpenSettings,
      ),
      CameraOffReason.unavailable => (
        'We couldn\'t start your camera',
        'Another app may be using it. Try again, or upload a file instead.',
        'Try again',
        onRetry,
      ),
    };
    return WmPanel(
      child: WmMessageState(
        icon: Icons.no_photography_outlined,
        title: title,
        message: message,
        actionLabel: label,
        onAction: action,
      ),
    );
  }
}
