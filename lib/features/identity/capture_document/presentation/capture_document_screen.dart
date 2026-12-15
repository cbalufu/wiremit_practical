import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/components.dart';
import 'package:wm_ui/tokens.dart';

import '../../../../core/camera/camera_off_reason.dart';
import '../../../../core/camera/camera_permission_sheet.dart';
import '../domain/document.dart';
import 'camera_off_panel.dart';
import 'capture_controls.dart';
import 'capture_document_state.dart';
import 'capture_document_view_model.dart';
import 'captured_document_view.dart';
import 'corner_scan.dart';
import 'document_wording.dart';

/// Step 1 of 3: photograph or upload an identity document.
class CaptureDocumentScreen extends ConsumerStatefulWidget {
  const CaptureDocumentScreen({super.key, required this.onDone});

  final ValueChanged<CapturedDocument> onDone;

  @override
  ConsumerState<CaptureDocumentScreen> createState() =>
      _CaptureDocumentScreenState();
}

class _CaptureDocumentScreenState extends ConsumerState<CaptureDocumentScreen> {
  late final AppLifecycleListener _lifecycle;
  var _explained = false;

  CaptureDocumentViewModel get _viewModel =>
      ref.read(captureDocumentViewModelProvider.notifier);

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
    ref.listen(captureDocumentViewModelProvider, (_, next) {
      if (next.stage case CameraOff(reason: CameraOffReason.notAsked)
          when !_explained) {
        unawaited(_explainCamera());
      }
    });
    final state = ref.watch(captureDocumentViewModelProvider);
    final stage = state.stage;

    return Scaffold(
      appBar: AppBar(title: const Text('Verify identity')),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                WmSpace.screen,
                WmSpace.sm,
                WmSpace.screen,
                WmSpace.xl,
              ),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const WmStepIndicator(
                      current: 1,
                      total: 3,
                      label: 'Identity document',
                    ),
                    const SizedBox(height: WmSpace.lg),
                    if (stage is Captured)
                      CapturedDocumentView(document: stage.document)
                    else
                      ..._capture(state),
                  ],
                ),
              ),
            ),
            // Keeps the buttons in thumb reach, or after the content when large
            // text fills the screen.
            SliverFillRemaining(
              hasScrollBody: false,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    WmSpace.screen,
                    0,
                    WmSpace.screen,
                    WmSpace.lg,
                  ),
                  child: switch (stage) {
                    Captured(:final document) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        WmButton(
                          label: document.fileName == null
                              ? 'Use this photo'
                              : 'Use this file',
                          onPressed: () => widget.onDone(document),
                        ),
                        const SizedBox(height: WmSpace.sm),
                        WmButton(
                          label: document.fileName == null
                              ? 'Retake'
                              : 'Choose again',
                          variant: WmButtonVariant.secondary,
                          onPressed: document.fileName == null
                              ? _viewModel.restart
                              : _viewModel.upload,
                        ),
                      ],
                    ),
                    _ => CaptureControls(
                      stage: stage,
                      onTakePhoto: _viewModel.takePhoto,
                      onUpload: _viewModel.upload,
                    ),
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _capture(CaptureDocumentState state) {
    final stage = state.stage;
    final c = context.wmColors;
    final (hint, hintColor) = switch (stage) {
      Scanning(photoFailed: true) => (
        'That photo didn\'t work. Please take it again.',
        c.error,
      ),
      Scanning(scan: (found: _, :final cutOff?)) => (
        'Move back a little: the ${cutOff.label} corner is cut off.',
        c.error,
      ),
      Scanning(:final scan) when allCornersFound(scan) => (
        'All 4 corners found. Hold still and take the photo.',
        c.success,
      ),
      Uploading() => ('Checking your file', c.textPrimary),
      _ => (state.type.framingHint, c.textPrimary),
    };

    return [
      // A change halfway through would label the wrong document.
      AbsorbPointer(
        absorbing:
            stage is Uploading || (stage is Scanning && stage.takingPhoto),
        child: WmSegmentedControl(
          options: {for (final type in DocumentType.values) type: type.label},
          selected: state.type,
          onChanged: _viewModel.selectType,
        ),
      ),
      const SizedBox(height: WmSpace.lg),
      switch (stage) {
        CameraOff(:final reason) => CameraOffPanel(
          reason: reason,
          onAllow: reason == CameraOffReason.notAsked
              ? _explainCamera
              : _viewModel.allowCamera,
          onOpenSettings: _viewModel.openSettings,
          onRetry: _viewModel.restart,
        ),
        Scanning(:final camera, :final scan) => WmCameraFrame(
          found: scan.found,
          cutOff: scan.cutOff,
          child: camera.buildPreview(),
        ),
        _ => WmSkeletonGroup(
          label: stage is Uploading
              ? 'Checking your file'
              : 'Starting your camera',
          child: const AspectRatio(
            aspectRatio: 4 / 3,
            child: WmSkeleton(height: double.infinity),
          ),
        ),
      },
      const SizedBox(height: WmSpace.lg),
      if (state.uploadError case final error?) ...[
        Semantics(
          liveRegion: true,
          child: WmBanner(
            icon: Icons.error_outline,
            tone: WmTone.error,
            message: error.message,
          ),
        ),
        const SizedBox(height: WmSpace.lg),
      ],
      // With the camera off there is no frame to fit anything into.
      if (stage is! CameraOff) ...[
        Semantics(
          liveRegion: true,
          child: Text(
            hint,
            textAlign: TextAlign.center,
            style: WmType.body.copyWith(color: hintColor),
          ),
        ),
        const SizedBox(height: WmSpace.md),
      ],
      const CaptureTips(),
    ];
  }
}
