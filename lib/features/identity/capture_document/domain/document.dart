import 'dart:typed_data';

enum DocumentType { passport, nationalId, licence }

enum DocumentFormat { jpg, png, pdf }

/// A document the person photographed or uploaded.
///
/// The bytes are held in memory only. Anything written to storage has to be
/// encrypted first.
class CapturedDocument {
  const CapturedDocument({
    required this.type,
    required this.format,
    required this.bytes,
    this.fileName,
  });

  final DocumentType type;
  final DocumentFormat format;
  final Uint8List bytes;

  /// Set for an upload, null for a photo.
  final String? fileName;
}
