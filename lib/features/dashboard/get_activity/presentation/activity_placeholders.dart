import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/components.dart';
import 'package:wm_ui/tokens.dart';

class ActivitySkeleton extends StatelessWidget {
  const ActivitySkeleton({super.key, required this.rows});

  final int rows;

  @override
  Widget build(BuildContext context) => WmSkeletonGroup(
    label: 'Loading your activity',
    child: Column(
      children: [
        for (var i = 0; i < rows; i++)
          const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: WmSpace.lg,
              vertical: WmSpace.md,
            ),
            child: Row(
              children: [
                WmSkeleton(width: 40, height: 40),
                SizedBox(width: WmSpace.md),
                Expanded(child: WmSkeleton(height: 20)),
                SizedBox(width: WmSpace.xl),
                WmSkeleton(width: 72, height: 20),
              ],
            ),
          ),
      ],
    ),
  );
}

class NoActivity extends StatelessWidget {
  const NoActivity({super.key, required this.onSend});

  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) => WmMessageState(
    icon: Icons.arrow_upward,
    title: 'No activity yet',
    message: 'When you send or receive money, it shows up here.',
    actionLabel: 'Send money',
    onAction: onSend,
  );
}

class ActivityError extends StatelessWidget {
  const ActivityError({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => WmMessageState(
    icon: Icons.warning_amber_outlined,
    tone: WmTone.warning,
    title: 'We couldn\'t load your activity',
    message: 'Check your connection, then try again.',
    actionLabel: 'Try again',
    onAction: onRetry,
  );
}
