import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/components.dart';

import 'capture_document/domain/document.dart';
import 'capture_document/presentation/capture_document_screen.dart';

/// Leads from the document to the selfie check and the review. Leaving it
/// drops everything captured so far.
class IdentityFlow extends StatefulWidget {
  const IdentityFlow({super.key});

  @override
  State<IdentityFlow> createState() => _IdentityFlowState();
}

class _IdentityFlowState extends State<IdentityFlow> {
  CapturedDocument? _document;

  @override
  Widget build(BuildContext context) => _document == null
      ? CaptureDocumentScreen(
          onDone: (document) => setState(() => _document = document),
        )
      : const _SelfiePlaceholder();
}

/// Holds step 2 until the selfie check is built.
class _SelfiePlaceholder extends StatelessWidget {
  const _SelfiePlaceholder();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Verify identity')),
    body: const Center(
      child: SingleChildScrollView(
        child: WmMessageState(
          icon: Icons.face_outlined,
          title: 'Selfie check',
          message: 'This step isn\'t here yet.',
        ),
      ),
    ),
  );
}
