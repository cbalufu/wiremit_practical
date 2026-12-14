import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'placeholder_camera.dart';

enum CameraFacing { back, front }

/// An open camera. The phone's own, or a stand-in where there isn't one.
abstract interface class CameraSource {
  /// Fills whatever space it is given.
  Widget buildPreview();

  /// The photo, kept in memory only, or null if it couldn't be taken.
  Future<Uint8List?> takePhoto();

  Future<void> close();
}

class DeviceCamera implements CameraSource {
  DeviceCamera._(this._controller);

  /// Null when there is no camera or it won't start.
  static Future<DeviceCamera?> open(CameraFacing facing) async {
    CameraController? controller;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return null;

      final lens = switch (facing) {
        CameraFacing.back => CameraLensDirection.back,
        CameraFacing.front => CameraLensDirection.front,
      };
      controller = CameraController(
        cameras.firstWhere(
          (camera) => camera.lensDirection == lens,
          orElse: () => cameras.first,
        ),
        ResolutionPreset.high,
        enableAudio: false,
      );
      await controller.initialize();
      return DeviceCamera._(controller);
    } on CameraException {
      await controller?.dispose();
      return null;
    }
  }

  final CameraController _controller;

  @override
  Widget buildPreview() => ClipRect(
    child: FittedBox(
      fit: BoxFit.cover,
      // Any width works: the preview sets its own height, then both scale.
      child: SizedBox(width: 300, child: CameraPreview(_controller)),
    ),
  );

  @override
  Future<Uint8List?> takePhoto() async {
    try {
      final file = await _controller.takePicture();
      try {
        return await file.readAsBytes();
      } finally {
        // The camera writes an unencrypted copy. Never leave it behind.
        await File(file.path).delete();
      }
    } on CameraException {
      return null;
    } on FileSystemException {
      return null;
    }
  }

  @override
  Future<void> close() => _controller.dispose();
}

typedef OpenCamera = Future<CameraSource?> Function(CameraFacing facing);

/// Opens the phone's camera. Debug builds fall back to a placeholder, so the
/// flow can be finished on a simulator; a release build never fakes a photo.
final openCameraProvider = Provider<OpenCamera>(
  (ref) =>
      (facing) async =>
          await DeviceCamera.open(facing) ??
          (kDebugMode ? const PlaceholderCamera() : null),
);
