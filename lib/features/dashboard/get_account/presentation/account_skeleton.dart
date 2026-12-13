import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/components.dart';
import 'package:wm_ui/tokens.dart';

/// The balance and card, in outline, while the account loads.
class AccountSkeleton extends StatelessWidget {
  const AccountSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const WmSkeletonGroup(
    label: 'Loading your account',
    child: Column(
      children: [
        WmPanel(
          padding: EdgeInsets.all(WmSpace.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WmSkeleton(width: 120),
              SizedBox(height: WmSpace.md),
              WmSkeleton(width: 220, height: 32),
              SizedBox(height: WmSpace.md),
              WmSkeleton(width: 96),
            ],
          ),
        ),
        SizedBox(height: WmSpace.lg),
        WmPanel(
          padding: EdgeInsets.all(WmSpace.lg),
          child: Row(
            children: [
              WmSkeleton(width: 48, height: 32),
              SizedBox(width: WmSpace.md),
              Expanded(child: WmSkeleton(height: 20)),
            ],
          ),
        ),
      ],
    ),
  );
}
