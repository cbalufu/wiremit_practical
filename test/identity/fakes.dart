import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:wire/core/camera/camera_permission.dart';
import 'package:wire/core/camera/camera_source.dart';

/// The smallest PNG there is: one transparent pixel.
final Uint8List tinyPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA'
  '60e6kgAAAABJRU5ErkJggg==',
);

class FakeCameraPermission implements CameraPermission {
  FakeCameraPermission(this.access, {CameraAccess? afterAsking})
    : afterAsking = afterAsking ?? access;

  CameraAccess access;
  CameraAccess afterAsking;
  int timesAsked = 0;
  bool openedSettings = false;

  @override
  Future<CameraAccess> check() async => access;

  @override
  Future<CameraAccess> request() async {
    timesAsked++;
    return access = afterAsking;
  }

  @override
  Future<void> openSettings() async => openedSettings = true;
}

class FakeCamera implements CameraSource {
  FakeCamera({this.photo});

  /// Null stands for a photo that failed.
  Uint8List? photo;
  bool closed = false;

  @override
  Widget buildPreview() => const SizedBox.expand();

  @override
  Future<Uint8List?> takePhoto() async => photo;

  @override
  Future<void> close() async => closed = true;
}
