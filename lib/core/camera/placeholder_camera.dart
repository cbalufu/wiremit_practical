import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/tokens.dart';

import 'camera_source.dart';

/// Stands in for the camera on a simulator. Its photo is a plain grey sample.
class PlaceholderCamera implements CameraSource {
  const PlaceholderCamera();

  static const _background = Color(0xFF1F2937);

  @override
  Widget buildPreview() => ColoredBox(
    color: _background,
    child: Center(
      child: Text(
        'Camera preview\n(no camera found)',
        textAlign: TextAlign.center,
        style: WmType.caption.copyWith(color: Colors.white),
      ),
    ),
  );

  @override
  Future<Uint8List?> takePhoto() async {
    const size = Size(800, 600);
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..drawRect(Offset.zero & size, Paint()..color = _background)
      ..drawRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(80),
          const Radius.circular(24),
        ),
        Paint()..color = const Color(0xFF9CA3AF),
      );
    final picture = recorder.endRecording();
    final image = await picture.toImage(size.width ~/ 1, size.height ~/ 1);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    picture.dispose();
    return png?.buffer.asUint8List();
  }

  @override
  Future<void> close() async {}
}
