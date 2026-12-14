import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../clock/clock.dart';
import '../storage/secure_store.dart';
import 'attempt_access.dart';
import 'attempt_record.dart';

/// Counts wrong answers for one check, such as `identity` or `wallet`, and
/// remembers them between launches.
///
/// Each [name] has its own count, so failing one check doesn't lock the other.
/// Only call [miss] for a wrong answer, never for a call that didn't get one.
class AttemptLimiter extends Notifier<AttemptRecord> {
  AttemptLimiter(this.name);

  final String name;

  String get _key => 'attempts_$name';

  @override
  AttemptRecord build() {
    final saved = ref.watch(secureStoreProvider).read(_key);
    if (saved == null) return const AttemptRecord();

    try {
      return AttemptRecord.fromJson(jsonDecode(saved) as Map<String, dynamic>);
    } catch (_) {
      // Nobody could repair unreadable data, so it must not lock them out.
      return const AttemptRecord();
    }
  }

  /// Whether another try is allowed right now. Ask again as time passes: a wait
  /// ending doesn't notify listeners.
  AttemptAccess check() => state.accessAt(ref.read(clockProvider)());

  Future<void> miss() => _save(state.addMiss(ref.read(clockProvider)()));

  /// Call after a right answer.
  Future<void> clear() => _save(const AttemptRecord());

  Future<void> _save(AttemptRecord record) {
    state = record;
    return ref
        .read(secureStoreProvider)
        .write(_key, jsonEncode(record.toJson()));
  }
}

final attemptLimiterProvider =
    NotifierProvider.family<AttemptLimiter, AttemptRecord, String>(
      AttemptLimiter.new,
    );
