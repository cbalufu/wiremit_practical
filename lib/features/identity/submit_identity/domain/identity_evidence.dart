import 'dart:typed_data';

/// What the person sends for review: their document and their selfie.
///
/// Held in memory only, like the photos it comes from.
class IdentityEvidence {
  const IdentityEvidence({
    required this.documentKind,
    required this.documentName,
    required this.document,
    required this.documentIsImage,
    required this.selfie,
  });

  /// The kind as the API names it, such as `passport`.
  final String documentKind;

  /// The kind as the person reads it, such as "Passport".
  final String documentName;
  final Uint8List document;

  /// False for a PDF, which can't be shown as a picture.
  final bool documentIsImage;
  final Uint8List selfie;
}
