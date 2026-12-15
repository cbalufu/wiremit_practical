import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/components.dart';
import 'package:wm_ui/tokens.dart';

import '../../../../core/camera/camera_off_reason.dart';
import '../../../../core/camera/camera_permission_sheet.dart';
import '../../../../core/formatters/dates.dart';
import 'liveness_wording.dart';
import 'selfie_state.dart';
import 'selfie_view_model.dart';

/// Step 2 of 3: follow the prompts so we know a real person is there.
class SelfieScreen extends ConsumerStatefulWidget {
  const SelfieScreen({super.key, required this.onDone});

  /// Gets the selfie, kept in memory only.
  final ValueChanged<Uint8List> onDone;

  @override
  ConsumerState<SelfieScreen> createState() => _SelfieScreenState();
}

class _SelfieScreenState extends ConsumerState<SelfieScreen> {
  late final AppLifecycleListener _lifecycle;
  var _explained = false;

  SelfieViewModel get _viewModel => ref.read(selfieViewModelProvider.notifier);

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => _viewModel.pause(),
      onResume: () => unawaited(_viewModel.resume()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _explainCamera() async {
    _explained = true;
    final agreed = await showCameraPermissionSheet(context);
    if (agreed && mounted) await _viewModel.allowCamera();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(selfieViewModelProvider, (_, next) {
      if (next case SelfieCameraOff(reason: CameraOffReason.notAsked)
          when !_explained) {
        unawaited(_explainCamera());
      }
    });
    final state = ref.watch(selfieViewModelProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Verify identity')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            WmSpace.screen,
            WmSpace.sm,
            WmSpace.screen,
            WmSpace.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const WmStepIndicator(
                current: 2,
                total: 3,
                label: 'Selfie check',
              ),
              const SizedBox(height: WmSpace.lg),
              ..._body(state),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _body(SelfieState state) {
    final c = context.wmColors;
    return switch (state) {
      SelfieStarting() => [
        const WmSkeletonGroup(
          label: 'Starting your camera',
          child: _Oval(child: WmSkeleton(height: double.infinity)),
        ),
      ],
      SelfieReady(:final camera) => [
        _Oval(child: camera.buildPreview()),
        const SizedBox(height: WmSpace.lg),
        Semantics(
          header: true,
          child: Text(
            'Get ready',
            textAlign: TextAlign.center,
            style: WmType.title.copyWith(color: c.textPrimary),
          ),
        ),
        const SizedBox(height: WmSpace.sm),
        Text(
          'We\'ll ask you to move your head 4 times. Each step has '
          '8 seconds.',
          textAlign: TextAlign.center,
          style: WmType.body.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: WmSpace.lg),
        const _Tip(icon: Icons.light_mode_outlined, text: 'Find good light'),
        const _Tip(
          icon: Icons.face_outlined,
          text: 'Take off sunglasses, a hat or a mask',
        ),
        const _Tip(
          icon: Icons.person_outline,
          text: 'Make sure you\'re the only one in view',
        ),
        const SizedBox(height: WmSpace.lg),
        WmButton(label: 'Start', onPressed: _viewModel.start),
      ],
      SelfieChecking(:final camera, :final session) => [
        _Oval(child: camera.buildPreview()),
        const SizedBox(height: WmSpace.lg),
        Text(
          'Step ${session.step + 1} of ${session.prompts.length}',
          textAlign: TextAlign.center,
          style: WmType.caption.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: WmSpace.xs),
        Semantics(
          liveRegion: true,
          child: Text(
            session.current.instruction,
            textAlign: TextAlign.center,
            style: WmType.title.copyWith(color: c.textPrimary),
          ),
        ),
        const SizedBox(height: WmSpace.sm),
        // Says the pose was seen, so the person holds it instead of moving on.
        // Kept in place when empty, so the layout doesn't jump.
        Text(
          session.holdingSince == null ? '' : 'That\'s it, hold still',
          textAlign: TextAlign.center,
          style: WmType.body.copyWith(color: c.success),
        ),
      ],
      SelfiePassed(:final photo) => [
        _Oval(
          child: Image.memory(
            photo,
            fit: BoxFit.cover,
            semanticLabel: 'Your selfie',
          ),
        ),
        const SizedBox(height: WmSpace.lg),
        WmButton(label: 'Continue', onPressed: () => widget.onDone(photo)),
        const SizedBox(height: WmSpace.sm),
        WmButton(
          label: 'Retake',
          variant: WmButtonVariant.secondary,
          onPressed: _viewModel.tryAgain,
        ),
      ],
      SelfieMissed(:final why, :final triesLeft) => [
        WmMessageState(
          icon: Icons.face_retouching_off_outlined,
          tone: WmTone.warning,
          title: why.title,
          message:
              '${why.advice} You have $triesLeft '
              '${triesLeft == 1 ? 'try' : 'tries'} left.',
          actionLabel: 'Try again',
          onAction: _viewModel.tryAgain,
        ),
      ],
      SelfiePhotoFailed() => [
        WmMessageState(
          icon: Icons.no_photography_outlined,
          title: 'We couldn\'t take your photo',
          message: 'You did everything right. Please try once more.',
          actionLabel: 'Try again',
          onAction: _viewModel.tryAgain,
        ),
      ],
      SelfieCoolingDown(:final until) => [
        WmMessageState(
          icon: Icons.timer_outlined,
          tone: WmTone.warning,
          title: 'Too many tries',
          message:
              'For your security, you can try the selfie check again at '
              '${formatTime(until)}.',
          actionLabel: 'Back to home',
          onAction: () => Navigator.of(context).maybePop(),
        ),
      ],
      SelfieDailyCap(:final until) => [
        WmMessageState(
          icon: Icons.lock_clock_outlined,
          tone: WmTone.error,
          title: 'Try again tomorrow',
          message:
              'You\'ve reached today\'s limit for the selfie check. You can '
              'try again at ${formatTime(until)} tomorrow, or contact '
              'support.',
          actionLabel: 'Back to home',
          onAction: () => Navigator.of(context).maybePop(),
        ),
      ],
      SelfieCameraOff(:final reason) => [
        _CameraOffPanel(
          reason: reason,
          onAllow: reason == CameraOffReason.notAsked
              ? _explainCamera
              : _viewModel.allowCamera,
          onOpenSettings: _viewModel.openSettings,
          onRetry: _viewModel.tryAgain,
        ),
      ],
    };
  }
}

/// The face goes in an upright oval, like a mirror.
class _Oval extends StatelessWidget {
  const _Oval({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 280),
      child: AspectRatio(
        aspectRatio: 3 / 4,
        child: ClipOval(child: child),
      ),
    ),
  );
}

class _Tip extends StatelessWidget {
  const _Tip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: WmSpace.sm),
      child: Row(
        children: [
          Icon(icon, size: 20, color: c.textSecondary),
          const SizedBox(width: WmSpace.sm),
          Expanded(
            child: Text(
              text,
              style: WmType.body.copyWith(color: c.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

extension on SelfieMiss {
  String get title => switch (this) {
    SelfieMiss.timedOut => 'Time ran out',
    SelfieMiss.faceLost => 'We lost sight of your face',
    SelfieMiss.severalFaces => 'Only you should be in the picture',
  };

  String get advice => switch (this) {
    SelfieMiss.timedOut =>
      'Each step has 8 seconds. Move as soon as you see it, and hold the pose '
          'for a moment.',
    SelfieMiss.faceLost =>
      'Keep your face inside the oval, and turn just far enough.',
    SelfieMiss.severalFaces =>
      'We saw another face. Find a spot where you\'re on your own.',
  };
}

class _CameraOffPanel extends StatelessWidget {
  const _CameraOffPanel({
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
        'Turn it on to take a quick selfie.',
        'Allow camera',
        onAllow,
      ),
      CameraOffReason.denied => (
        'We can\'t use your camera yet',
        'The selfie check needs your camera, so we can see you\'re really '
            'there. You can allow it now.',
        'Allow camera',
        onAllow,
      ),
      CameraOffReason.blocked => (
        'Camera access is turned off',
        'To take your selfie, allow the camera for Wiremit in your phone\'s '
            'settings.',
        'Open settings',
        onOpenSettings,
      ),
      CameraOffReason.unavailable => (
        'We couldn\'t start your camera',
        'Another app may be using it. Close it and try again.',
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
