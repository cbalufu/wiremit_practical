import 'attempt_access.dart';

/// Tracks misses, rounds, and the current lockout period.
class AttemptRecord {
  const AttemptRecord({
    this.misses = 0,
    this.rounds = 0,
    this.firstRoundEndedAt,
    this.blockedUntil,
    this.lastMissAt,
  });

  final int misses;
  final int rounds;

  /// Starts the 24-hour limit; completing round two does not extend it.
  final DateTime? firstRoundEndedAt;
  final DateTime? blockedUntil;
  final DateTime? lastMissAt;

  static const int maxTries = 3;
  static const int maxRounds = 2;
  static const Duration coolDownDuration = Duration(minutes: 15);
  static const Duration dailyCapDuration = Duration(hours: 24);

  AttemptAccess accessAt(DateTime clock) {
    final now = _now(clock);
    final blockedUntil = this.blockedUntil;

    if (blockedUntil != null && now.isBefore(blockedUntil)) {
      return rounds >= maxRounds
          ? DailyCap(blockedUntil)
          : CoolingDown(blockedUntil);
    }

    final triesLeft = maxTries - misses;
    return Allowed(triesLeft);
  }

  AttemptRecord addMiss(DateTime clock) {
    final now = _now(clock);
    final blockedUntil = this.blockedUntil;
    final firstRoundEndedAt = this.firstRoundEndedAt;

    if (blockedUntil != null && now.isBefore(blockedUntil)) return this;

    var currentRounds = rounds;
    var currentFirstRoundEndedAt = firstRoundEndedAt;
    var currentBlockedUntil = blockedUntil;

    if (firstRoundEndedAt != null &&
        !now.isBefore(firstRoundEndedAt.add(dailyCapDuration))) {
      currentRounds = 0;
      currentFirstRoundEndedAt = null;
      currentBlockedUntil = null;
    }

    final newMisses = misses + 1;
    final roundEnded = newMisses >= maxTries;
    final newRounds = roundEnded ? currentRounds + 1 : currentRounds;
    final newFirstRoundEndedAt = roundEnded && newRounds == 1
        ? now
        : currentFirstRoundEndedAt;
    final newBlockedUntil = !roundEnded
        ? currentBlockedUntil
        : newRounds == 1
        ? now.add(coolDownDuration)
        : newFirstRoundEndedAt!.add(dailyCapDuration);

    return AttemptRecord(
      misses: roundEnded ? 0 : newMisses,
      rounds: newRounds,
      firstRoundEndedAt: newFirstRoundEndedAt,
      blockedUntil: newBlockedUntil,
      lastMissAt: now,
    );
  }

  /// The later of [clock] and the last miss, so moving the clock back
  /// doesn't shorten a wait.
  DateTime _now(DateTime clock) {
    final lastMiss = lastMissAt;
    return lastMiss != null && lastMiss.isAfter(clock) ? lastMiss : clock;
  }

  Map<String, dynamic> toJson() => {
    'misses': misses,
    'rounds': rounds,
    'firstRoundEndedAt': firstRoundEndedAt?.toUtc().toIso8601String(),
    'blockedUntil': blockedUntil?.toUtc().toIso8601String(),
    'lastMissAt': lastMissAt?.toUtc().toIso8601String(),
  };

  factory AttemptRecord.fromJson(Map<String, dynamic> json) => AttemptRecord(
    misses: json['misses'] as int,
    rounds: json['rounds'] as int,
    firstRoundEndedAt: json['firstRoundEndedAt'] != null
        ? _date(json['firstRoundEndedAt'])
        : null,
    blockedUntil: json['blockedUntil'] != null
        ? _date(json['blockedUntil'])
        : null,
    lastMissAt: json['lastMissAt'] != null ? _date(json['lastMissAt']) : null,
  );

  static DateTime? _date(Object? value) =>
      value == null ? null : DateTime.parse(value as String).toLocal();
}
