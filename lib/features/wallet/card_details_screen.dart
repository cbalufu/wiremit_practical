import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/components.dart';

/// Holds the Card tab until the wallet flow is built.
class CardDetailsScreen extends StatelessWidget {
  const CardDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: SingleChildScrollView(
      child: WmMessageState(
        icon: Icons.credit_card,
        title: 'Your card',
        message: 'Card details aren\'t here yet.',
      ),
    ),
  );
}
