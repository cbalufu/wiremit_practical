import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wire/core/fake_api/seeded_activity.dart';
import 'package:wire/core/formatters/money.dart';
import 'package:wire/core/result/result.dart';
import 'package:wire/features/dashboard/get_activity/data/activity_dto.dart';
import 'package:wire/features/dashboard/get_activity/data/activity_repository.dart';
import 'package:wire/features/dashboard/get_activity/domain/activity_item.dart';
import 'package:wire/features/dashboard/get_activity/presentation/activity_view_model.dart';

final now = DateTime(2026, 12, 14, 8, 37);

class StubActivityRepository implements ActivityRepository {
  var failing = false;

  /// When set, calls wait for it.
  Completer<void>? gate;
  final offsets = <int>[];

  @override
  Future<Result<List<ActivityItem>>> getPage({
    required int offset,
    required int limit,
  }) async {
    offsets.add(offset);
    await gate?.future;
    if (failing) return const Failed();
    return Ok([
      for (var i = offset; i < offset + limit && i < seededActivityCount; i++)
        ActivityDto.fromJson(seededActivity(i, now: now)).toDomain(),
    ]);
  }
}

ActivityItem named(String name) => ActivityItem(
  id: 'txn',
  name: name,
  amount: const Money(currency: 'USD', minorUnits: 100),
  received: false,
  status: ActivityStatus.paid,
  occurredAt: now,
);

void main() {
  test('initials come from two words, or the start of one', () {
    expect(named('Tariro M.').initials, 'TM');
    expect(named('Airtime').initials, 'AI');
    expect(named('City of Harare').initials, 'CH');
    expect(named('X').initials, 'X');
  });

  test('an unknown status is pending, never paid', () {
    final json = {...seededActivity(0, now: now), 'status': 'reversed'};
    expect(
      ActivityDto.fromJson(json).toDomain().status,
      ActivityStatus.pending,
    );
  });

  group('view model', () {
    late StubActivityRepository repository;
    late ProviderContainer container;

    setUp(() async {
      repository = StubActivityRepository();
      container = ProviderContainer.test(
        overrides: [activityRepositoryProvider.overrideWithValue(repository)],
      );
      container.read(activityViewModelProvider);
      await pumpEventQueue();
    });

    ActivityReady ready() =>
        container.read(activityViewModelProvider) as ActivityReady;
    ActivityViewModel model() =>
        container.read(activityViewModelProvider.notifier);

    test('pages through all 1,000 items without repeats', () async {
      while (ready().next != NextPage.none) {
        await model().loadMore();
      }

      final ids = ready().items.map((item) => item.id);
      expect(ids, hasLength(1000));
      expect(ids.toSet(), hasLength(1000));
    });

    test('asks for a page only once while it loads', () async {
      repository.gate = Completer();
      final loading = model().loadMore();
      await model().loadMore();
      expect(ready().next, NextPage.loading);

      repository.gate!.complete();
      await loading;
      expect(repository.offsets, [0, 50]);
    });

    test('a page that fails keeps the items and can be retried', () async {
      repository.failing = true;
      await model().loadMore();
      expect(ready().items, hasLength(50));
      expect(ready().next, NextPage.failed);

      repository.failing = false;
      await model().loadMore();
      expect(ready().items, hasLength(100));
    });

    test('a refresh drops a page that was still loading', () async {
      final oldPage = repository.gate = Completer();
      final loading = model().loadMore();
      repository.gate = null;
      await model().refresh();
      oldPage.complete();
      await loading;

      expect(ready().items, hasLength(50));
      expect(ready().next, NextPage.available);
    });

    test('a failed refresh keeps the items', () async {
      repository.failing = true;
      await model().refresh();

      expect(ready().items, hasLength(50));
    });
  });
}
