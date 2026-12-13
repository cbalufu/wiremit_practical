import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/components.dart';

import '../../../../core/identity/identity_status.dart';

/// Says why the card is locked and what to do about it. Nothing to show once
/// the customer is verified.
class IdentityBanner extends StatelessWidget {
  const IdentityBanner({
    super.key,
    required this.status,
    required this.onVerify,
  });

  final IdentityStatus status;
  final VoidCallback onVerify;

  @override
  Widget build(BuildContext context) => switch (status) {
    IdentityStatus.notStarted => WmBanner(
      icon: Icons.lock_outline,
      message: 'Verify your identity to unlock your card',
      actionLabel: 'Verify',
      onAction: onVerify,
    ),
    IdentityStatus.inReview => const WmBanner(
      icon: Icons.schedule,
      message:
          'We\'re checking your details. Your card unlocks once that\'s done.',
    ),
    IdentityStatus.verified => const SizedBox.shrink(),
  };
}
