import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import 'capture_document/domain/document.dart';
import 'capture_document/presentation/capture_document_screen.dart';
import 'capture_document/presentation/document_wording.dart';
import 'liveness_check/presentation/selfie_screen.dart';
import 'submit_identity/domain/identity_evidence.dart';
import 'submit_identity/presentation/review_identity_screen.dart';

/// Leads from the document to the selfie check and the review. Leaving it
/// drops everything captured so far.
class IdentityFlow extends StatefulWidget {
  const IdentityFlow({super.key, required this.onFinished});

  /// Closes the flow. The status may have changed, so the caller reloads.
  final VoidCallback onFinished;

  @override
  State<IdentityFlow> createState() => _IdentityFlowState();
}

class _IdentityFlowState extends State<IdentityFlow> {
  CapturedDocument? _document;
  Uint8List? _selfie;

  void _startAgain() => setState(() {
    _document = null;
    _selfie = null;
  });

  @override
  Widget build(BuildContext context) => switch ((_document, _selfie)) {
    (null, _) => CaptureDocumentScreen(
      onDone: (document) => setState(() => _document = document),
    ),
    (_, null) => SelfieScreen(
      onDone: (selfie) => setState(() => _selfie = selfie),
    ),
    (final document?, final selfie?) => ReviewIdentityScreen(
      evidence: IdentityEvidence(
        documentKind: switch (document.type) {
          DocumentType.passport => 'passport',
          DocumentType.nationalId => 'national_id',
          DocumentType.licence => 'driving_licence',
        },
        documentName: document.type.label,
        document: document.bytes,
        documentIsImage: document.format != DocumentFormat.pdf,
        selfie: selfie,
      ),
      onStartAgain: _startAgain,
      onFinished: widget.onFinished,
    ),
  };
}
