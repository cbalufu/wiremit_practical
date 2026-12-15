import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/components.dart';

import 'capture_document/domain/document.dart';
import 'capture_document/presentation/capture_document_screen.dart';
import 'liveness_check/presentation/selfie_screen.dart';

/// Leads from the document to the selfie check and the review. Leaving it
/// drops everything captured so far.
class IdentityFlow extends StatefulWidget {
  const IdentityFlow({super.key});

  @override
  State<IdentityFlow> createState() => _IdentityFlowState();
}

class _IdentityFlowState extends State<IdentityFlow> {
  CapturedDocument? _document;
  Uint8List? _selfie;

  @override
  Widget build(BuildContext context) => switch ((_document, _selfie)) {
    (null, _) => CaptureDocumentScreen(
      onDone: (document) => setState(() => _document = document),
    ),
    (_, null) => SelfieScreen(
      onDone: (selfie) => setState(() => _selfie = selfie),
    ),
    _ => const _ReviewPlaceholder(),
  };
}

/// Holds step 3 until the review is built.
class _ReviewPlaceholder extends StatelessWidget {
  const _ReviewPlaceholder();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Verify identity')),
    body: const Center(
      child: SingleChildScrollView(
        child: WmMessageState(
          icon: Icons.fact_check_outlined,
          title: 'Review',
          message: 'This step isn\'t here yet.',
        ),
      ),
    ),
  );
}
