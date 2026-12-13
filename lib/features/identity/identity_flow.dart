import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/components.dart';

/// Holds the route from the dashboard until verification is built.
class IdentityFlow extends StatelessWidget {
  const IdentityFlow({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Verify identity')),
    body: const Center(
      child: SingleChildScrollView(
        child: WmMessageState(
          icon: Icons.badge_outlined,
          title: 'Verify your identity',
          message: 'Verification isn\'t here yet.',
        ),
      ),
    ),
  );
}
