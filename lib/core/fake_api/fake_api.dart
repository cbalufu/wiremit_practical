import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../clock/clock.dart';
import '../result/result.dart';
import 'seeded_activity.dart';

/// How the fake API behaves. Only debug builds can change it.
enum FakeApiMode { normal, offline, noActivity }

/// Stands in for the whole backend: the one place to swap for a real one.
///
/// It answers with raw JSON after a delay, so repositories do the same work
/// they would over a network.
class FakeApi {
  FakeApi({
    required this.bundle,
    required this.now,
    required this.mode,
    this.delay = const Duration(milliseconds: 800),
  });

  final AssetBundle bundle;
  final DateTime Function() now;
  final FakeApiMode Function() mode;
  final Duration delay;

  /// Fixed for the session so later pages line up with the first.
  late final DateTime _activityStart = now();

  Future<Result<Map<String, Object?>>> getDashboard() => _answer(() async {
    final json = await bundle.loadString('assets/data/dashboard.json');
    return jsonDecode(json) as Map<String, Object?>;
  });

  Future<Result<List<Map<String, Object?>>>> getActivity({
    required int offset,
    required int limit,
  }) => _answer(() async {
    if (mode() == FakeApiMode.noActivity) return const [];
    return [
      for (var i = offset; i < offset + limit && i < seededActivityCount; i++)
        seededActivity(i, now: _activityStart),
    ];
  });

  Future<Result<T>> _answer<T>(Future<T> Function() body) async {
    await Future<void>.delayed(delay);
    if (mode() == FakeApiMode.offline) return Failed<T>();
    return Ok(await body());
  }
}

class FakeApiModeSetting extends Notifier<FakeApiMode> {
  @override
  FakeApiMode build() => FakeApiMode.normal;

  void select(FakeApiMode mode) {
    if (kDebugMode) state = mode;
  }
}

final fakeApiModeProvider = NotifierProvider<FakeApiModeSetting, FakeApiMode>(
  FakeApiModeSetting.new,
);

final fakeApiProvider = Provider<FakeApi>(
  (ref) => FakeApi(
    bundle: rootBundle,
    now: ref.watch(clockProvider),
    mode: () => ref.read(fakeApiModeProvider),
  ),
);
