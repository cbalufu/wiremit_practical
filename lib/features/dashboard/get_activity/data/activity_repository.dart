import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/fake_api/fake_api.dart';
import '../../../../core/result/result.dart';
import '../domain/activity_item.dart';
import 'activity_dto.dart';

abstract interface class ActivityRepository {
  /// Newest first. Fewer than [limit] items means there are no more.
  Future<Result<List<ActivityItem>>> getPage({
    required int offset,
    required int limit,
  });
}

class ApiActivityRepository implements ActivityRepository {
  const ApiActivityRepository(this._api);

  final FakeApi _api;

  @override
  Future<Result<List<ActivityItem>>> getPage({
    required int offset,
    required int limit,
  }) async => switch (await _api.getActivity(offset: offset, limit: limit)) {
    Ok(:final value) => Ok([
      for (final json in value) ActivityDto.fromJson(json).toDomain(),
    ]),
    Failed() => const Failed(),
  };
}

final activityRepositoryProvider = Provider<ActivityRepository>(
  (ref) => ApiActivityRepository(ref.watch(fakeApiProvider)),
);
