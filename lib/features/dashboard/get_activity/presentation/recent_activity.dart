import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/components.dart';
import 'package:wm_ui/tokens.dart';

import 'activity_placeholders.dart';
import 'activity_row.dart';
import 'activity_view_model.dart';

/// The latest few items, with a way to see the rest.
class RecentActivity extends ConsumerWidget {
  const RecentActivity({
    super.key,
    required this.onSeeAll,
    required this.onSend,
  });

  static const int _count = 5;

  final VoidCallback onSeeAll;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(activityViewModelProvider);
    final hasItems = state is ActivityReady && state.items.isNotEmpty;

    return Column(
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: WmSize.touchTarget),
          child: SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'Recent activity',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (hasItems)
                  WmButton(
                    label: 'See all',
                    variant: WmButtonVariant.text,
                    expand: false,
                    onPressed: onSeeAll,
                  ),
              ],
            ),
          ),
        ),
        WmPanel(
          child: switch (state) {
            ActivityLoading() => const ActivitySkeleton(rows: 3),
            ActivityFailed() => ActivityError(
              onRetry: ref.read(activityViewModelProvider.notifier).retry,
            ),
            ActivityReady(items: []) => NoActivity(onSend: onSend),
            ActivityReady(:final items) => Column(
              children: [
                for (final (i, item) in items.take(_count).indexed) ...[
                  if (i > 0) const Divider(),
                  ActivityRow(item),
                ],
              ],
            ),
          },
        ),
      ],
    );
  }
}
