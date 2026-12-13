import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/result/result.dart';
import '../data/activity_repository.dart';
import '../domain/activity_item.dart';

sealed class ActivityState {
  const ActivityState();
}

final class ActivityLoading extends ActivityState {
  const ActivityLoading();
}

final class ActivityReady extends ActivityState {
  const ActivityReady(this.items, {required this.next});

  final List<ActivityItem> items;
  final NextPage next;
}

final class ActivityFailed extends ActivityState {
  const ActivityFailed();
}

/// What lies past the last item loaded so far.
enum NextPage { available, loading, failed, none }

class ActivityViewModel extends Notifier<ActivityState> {
  static const int pageSize = 50;

  /// Counts refreshes, so a page asked for before one isn't added after it.
  var _refreshes = 0;

  @override
  ActivityState build() {
    unawaited(refresh());
    return const ActivityLoading();
  }

  /// Loads the first page again. Keeps the current items if that fails.
  Future<void> refresh() async {
    final refresh = ++_refreshes;
    final result = await _getPage(offset: 0);
    if (!ref.mounted || refresh != _refreshes) return;
    switch (result) {
      case Ok(value: final items):
        state = ActivityReady(items, next: _after(items));
      case Failed():
        final current = state;
        state = switch (current) {
          // Any page that was loading has been dropped, so offer it again.
          ActivityReady(:final items, next: NextPage.loading) => ActivityReady(
            items,
            next: NextPage.available,
          ),
          ActivityReady() => current,
          _ => const ActivityFailed(),
        };
    }
  }

  Future<void> retry() {
    state = const ActivityLoading();
    return refresh();
  }

  /// Does nothing while a page is loading or once they all have.
  Future<void> loadMore() async {
    final current = state;
    if (current is! ActivityReady) return;
    if (current.next case NextPage.loading || NextPage.none) return;

    final refresh = _refreshes;
    final items = current.items;
    state = ActivityReady(items, next: NextPage.loading);
    final result = await _getPage(offset: items.length);
    if (!ref.mounted || refresh != _refreshes) return;
    state = switch (result) {
      Ok(value: final more) => ActivityReady([
        ...items,
        ...more,
      ], next: _after(more)),
      Failed() => ActivityReady(items, next: NextPage.failed),
    };
  }

  Future<Result<List<ActivityItem>>> _getPage({required int offset}) => ref
      .read(activityRepositoryProvider)
      .getPage(offset: offset, limit: pageSize);

  static NextPage _after(List<ActivityItem> page) =>
      page.length < pageSize ? NextPage.none : NextPage.available;
}

final activityViewModelProvider =
    NotifierProvider<ActivityViewModel, ActivityState>(ActivityViewModel.new);
