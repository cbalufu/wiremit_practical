import 'dart:io';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef PickedFile = ({String name, Uint8List bytes});

/// Thrown when a file was chosen but couldn't be read.
class UnreadableFile implements Exception {
  const UnreadableFile();
}

/// Lets the person choose a file. Null if they change their mind.
typedef PickDocument = Future<PickedFile?> Function();

Future<PickedFile?> pickDocument() async {
  try {
    final file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(
          label: 'JPG, PNG or PDF',
          mimeTypes: ['image/jpeg', 'image/png', 'application/pdf'],
          uniformTypeIdentifiers: [
            'public.jpeg',
            'public.png',
            'com.adobe.pdf',
          ],
        ),
      ],
    );
    if (file == null) return null;
    try {
      return (name: file.name, bytes: await file.readAsBytes());
    } finally {
      await _deleteCopy(file.path);
    }
  } on Exception {
    // The plugin and the file system each have their own.
    throw const UnreadableFile();
  }
}

/// Android and iOS hand over a copy in the app's temporary folder, never the
/// original, and leave it there unencrypted.
Future<void> _deleteCopy(String path) async {
  if (!Platform.isAndroid && !Platform.isIOS) return;
  final copy = File(path);
  if (await copy.exists()) await copy.delete();
}

final pickDocumentProvider = Provider<PickDocument>((ref) => pickDocument);
