import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/components.dart';
import 'package:wm_ui/tokens.dart';

import 'activity_placeholders.dart';
import 'activity_row.dart';
import 'activity_view_model.dart';

/// All activity. Rows are built as they scroll into view, and each page is
/// asked for before the last one runs out.
class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key, required this.onSend});

  final VoidCallback onSend;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final model = ref.read(activityViewModelProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Activity')),
      body: switch (ref.watch(activityViewModelProvider)) {
        ActivityLoading() => const SingleChildScrollView(
          child: ActivitySkeleton(rows: 8),
        ),
        ActivityFailed() => SingleChildScrollView(
          child: ActivityError(onRetry: model.retry),
        ),
        ActivityReady(items: []) => SingleChildScrollView(
          child: NoActivity(onSend: onSend),
        ),
        ActivityReady(:final items, :final next) => RefreshIndicator(
          onRefresh: model.refresh,
          child: NotificationListener<ScrollUpdateNotification>(
            onNotification: (scroll) {
              // A failed page waits for the person to ask again.
              if (next == NextPage.available &&
                  scroll.metrics.extentAfter < 1000) {
                unawaited(model.loadMore());
              }
              return false;
            },
            child: ListView.separated(
              itemCount: items.length + 1,
              separatorBuilder: (_, _) => const Divider(),
              itemBuilder: (_, i) => i < items.length
                  ? ActivityRow(items[i])
                  : _ListEnd(next: next, onRetry: model.loadMore),
            ),
          ),
        ),
      },
    );
  }
}

class _ListEnd extends StatelessWidget {
  const _ListEnd({required this.next, required this.onRetry});

  final NextPage next;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: switch (next) {
      NextPage.available || NextPage.loading => const ActivitySkeleton(rows: 2),
      NextPage.failed => Padding(
        padding: const EdgeInsets.all(WmSpace.lg),
        child: Column(
          children: [
            Text(
              'We couldn\'t load more activity',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            WmButton(
              label: 'Try again',
              variant: WmButtonVariant.text,
              expand: false,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
      NextPage.none => Padding(
        padding: const EdgeInsets.all(WmSpace.xl),
        child: Text(
          'That\'s all your activity',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
    },
  );
}
