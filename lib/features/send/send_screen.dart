import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/components.dart';

/// The brief has a Send tab but no sending flow.
class SendScreen extends StatelessWidget {
  const SendScreen({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: SingleChildScrollView(
      child: WmMessageState(
        icon: Icons.arrow_upward,
        title: 'Sending isn\'t here yet',
        message: 'You\'ll be able to send money from this tab.',
      ),
    ),
  );
}
