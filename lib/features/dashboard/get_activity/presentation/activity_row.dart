import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/components.dart';

import '../../../../core/clock/clock.dart';
import '../../../../core/formatters/dates.dart';
import '../domain/activity_item.dart';

class ActivityRow extends ConsumerWidget {
  const ActivityRow(this.item, {super.key});

  final ActivityItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) => WmListRow(
    initials: item.initials,
    title: item.name,
    subtitle: formatDay(item.occurredAt, now: ref.watch(clockProvider)()),
    amount: item.received ? '+${item.amount}' : '${item.amount}',
    status: switch (item.status) {
      ActivityStatus.paid => const WmStatusChip.paid(),
      ActivityStatus.pending => const WmStatusChip.pending(),
      ActivityStatus.failed => const WmStatusChip.failed(),
      ActivityStatus.cancelled => const WmStatusChip.cancelled(),
    },
  );
}
