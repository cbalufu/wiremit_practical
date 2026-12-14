import 'package:flutter_test/flutter_test.dart';
import 'package:wire/core/attempt_limiter/attempt_access.dart';
import 'package:wire/core/attempt_limiter/attempt_record.dart';

void main() {
  test('two misses leave one try', () {
    final start = DateTime(2026, 12, 14, 9);
    final record = const AttemptRecord().addMiss(start).addMiss(start);

    expect(
      record.accessAt(start),
      isA<Allowed>().having((access) => access.triesLeft, 'triesLeft', 1),
    );
  });

  test('the third miss resets tries and starts a 15-minute wait', () {
    final start = DateTime(2026, 12, 14, 9);
    final record = _missThreeTimes(const AttemptRecord(), start);

    expect(record.rounds, 1);
    expect(record.firstRoundEndedAt, start);
    expect(
      record.accessAt(start.add(const Duration(minutes: 14, seconds: 59))),
      isA<CoolingDown>(),
    );
    expect(
      record.accessAt(start.add(const Duration(minutes: 15))),
      isA<Allowed>().having((access) => access.triesLeft, 'triesLeft', 3),
    );
  });

  test('a miss during a wait does not change the record', () {
    final start = DateTime(2026, 12, 14, 9);
    final record = _missThreeTimes(const AttemptRecord(), start);

    expect(
      identical(record.addMiss(start.add(const Duration(minutes: 1))), record),
      isTrue,
    );
  });

  test('a clock rollback after the third miss still reports a wait', () {
    final start = DateTime(2026, 12, 14, 9);
    final record = _missThreeTimes(const AttemptRecord(), start);

    expect(
      record.accessAt(start.subtract(const Duration(hours: 1))),
      isA<CoolingDown>().having(
        (access) => access.until,
        'until',
        start.add(AttemptRecord.coolDownDuration),
      ),
    );
  });

  test('the daily cap expires into a new first round', () {
    final firstRoundEndedAt = DateTime(2026, 12, 14, 9);
    final secondRoundStartedAt = firstRoundEndedAt.add(
      AttemptRecord.coolDownDuration,
    );
    final dailyCapEndsAt = firstRoundEndedAt.add(
      AttemptRecord.dailyCapDuration,
    );
    final firstRound = _missThreeTimes(
      const AttemptRecord(),
      firstRoundEndedAt,
    );
    final secondRound = _missThreeTimes(firstRound, secondRoundStartedAt);

    expect(
      secondRound.accessAt(dailyCapEndsAt.subtract(const Duration(seconds: 1))),
      isA<DailyCap>().having((access) => access.until, 'until', dailyCapEndsAt),
    );
    expect(
      secondRound.accessAt(dailyCapEndsAt),
      isA<Allowed>().having((access) => access.triesLeft, 'triesLeft', 3),
    );

    final nextRound = _missThreeTimes(secondRound, dailyCapEndsAt);
    expect(nextRound.rounds, 1);
    expect(nextRound.firstRoundEndedAt, dailyCapEndsAt);
    expect(
      nextRound.accessAt(dailyCapEndsAt),
      isA<CoolingDown>().having(
        (access) => access.until,
        'until',
        dailyCapEndsAt.add(AttemptRecord.coolDownDuration),
      ),
    );
  });

  test('the daily cap reset preserves misses in the current round', () {
    final firstRoundEndedAt = DateTime(2026, 12, 14, 9);
    final secondRoundStartedAt = firstRoundEndedAt.add(
      AttemptRecord.coolDownDuration,
    );
    final dailyCapEndsAt = firstRoundEndedAt.add(
      AttemptRecord.dailyCapDuration,
    );
    final firstRound = _missThreeTimes(
      const AttemptRecord(),
      firstRoundEndedAt,
    );
    final afterTwoMisses = firstRound
        .addMiss(secondRoundStartedAt)
        .addMiss(secondRoundStartedAt);

    expect(
      afterTwoMisses.accessAt(dailyCapEndsAt),
      isA<Allowed>().having((access) => access.triesLeft, 'triesLeft', 1),
    );

    final afterThirdMiss = afterTwoMisses.addMiss(dailyCapEndsAt);
    expect(afterThirdMiss.rounds, 1);
    expect(
      afterThirdMiss.accessAt(dailyCapEndsAt),
      isA<CoolingDown>().having(
        (access) => access.until,
        'until',
        dailyCapEndsAt.add(AttemptRecord.coolDownDuration),
      ),
    );
  });

  test('access and misses do not move earlier than the last miss time', () {
    final start = DateTime(2026, 12, 14, 9);
    final cooldownEndsAt = start.add(AttemptRecord.coolDownDuration);
    final afterCooldown = _missThreeTimes(
      const AttemptRecord(),
      start,
    ).addMiss(cooldownEndsAt);
    final earlierClock = cooldownEndsAt.subtract(const Duration(minutes: 1));

    expect(
      afterCooldown.accessAt(earlierClock),
      isA<Allowed>().having((access) => access.triesLeft, 'triesLeft', 2),
    );

    final updated = afterCooldown.addMiss(earlierClock);
    expect(updated.misses, 2);
    expect(updated.lastMissAt, cooldownEndsAt);
  });

  test('all populated fields survive a JSON round trip', () {
    final start = DateTime(2026, 12, 14, 9);
    final record = _missThreeTimes(
      const AttemptRecord(),
      start,
    ).addMiss(start.add(AttemptRecord.coolDownDuration));

    _expectSurvivesJson(record);
  });

  test('empty dates survive a JSON round trip', () {
    _expectSurvivesJson(const AttemptRecord());
  });
}

AttemptRecord _missThreeTimes(AttemptRecord record, DateTime at) {
  for (var i = 0; i < AttemptRecord.maxTries; i++) {
    record = record.addMiss(at);
  }
  return record;
}

void _expectSurvivesJson(AttemptRecord record) {
  final restored = AttemptRecord.fromJson(record.toJson());

  expect(restored.misses, record.misses);
  expect(restored.rounds, record.rounds);
  expect(restored.firstRoundEndedAt, record.firstRoundEndedAt);
  expect(restored.blockedUntil, record.blockedUntil);
  expect(restored.lastMissAt, record.lastMissAt);
}
