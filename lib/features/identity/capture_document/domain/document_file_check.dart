import 'dart:typed_data';

import 'document.dart';

const int maxDocumentBytes = 5 * 1024 * 1024;

enum DocumentFileProblem { tooLarge, wrongType }

/// What [bytes] really are, whatever the file is called. Null if it isn't a
/// format we accept.
DocumentFormat? documentFormatOf(Uint8List bytes) {
  for (final MapEntry(key: format, value: signature) in _signatures.entries) {
    if (bytes.length < signature.length) continue;
    if (Iterable<int>.generate(signature.length)
        .every((i) => bytes[i] == signature[i])) {
      return format;
    }
  }
  return null;
}

/// Null when the file can be used.
DocumentFileProblem? checkDocumentFile(Uint8List bytes) {
  if (bytes.length > maxDocumentBytes) return DocumentFileProblem.tooLarge;
  if (documentFormatOf(bytes) == null) return DocumentFileProblem.wrongType;
  return null;
}

const Map<DocumentFormat, List<int>> _signatures = {
  DocumentFormat.jpg: [0xFF, 0xD8, 0xFF],
  DocumentFormat.png: [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A],
  DocumentFormat.pdf: [0x25, 0x50, 0x44, 0x46, 0x2D], // %PDF-
};
