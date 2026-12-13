import 'dart:math';

const int seededActivityCount = 1000;

const _people = [
  'Tariro M.',
  'Chipo N.',
  'Tendai K.',
  'Farai C.',
  'Nyasha D.',
  'Kudzai P.',
  'Rutendo S.',
  'Tafadzwa G.',
  'Simba Z.',
  'Ruvimbo T.',
  'Blessing H.',
  'Mai Chikomo',
];

const _payees = [
  'ZESA token',
  'Airtime',
  'Home internet',
  'City of Harare',
  'School fees',
  'Corner pharmacy',
  'Mbare market',
  'Kombi fare',
];

/// The activity item at [index], newest first, as the API would send it.
///
/// Each item depends only on its index and the day of [now], so any page can be
/// made on its own and always comes out the same.
Map<String, Object?> seededActivity(int index, {required DateTime now}) {
  final random = Random(index);
  final fromPerson = random.nextInt(3) > 0;
  final name = fromPerson
      ? _people[random.nextInt(_people.length)]
      : _payees[random.nextInt(_payees.length)];
  final cents = random.nextInt(4) == 0 ? random.nextInt(100) : 0;
  final received = fromPerson && random.nextInt(4) == 0;
  final outcome = random.nextInt(100);

  final row = switch (index) {
    0 => ('Tariro M.', 10000, 'sent', 'paid'),
    1 => ('Chipo N.', 4500, 'sent', 'pending'),
    2 => ('ZESA token', 2000, 'sent', 'failed'),
    _ => (
      name,
      (5 + random.nextInt(fromPerson ? 240 : 60)) * 100 + cents,
      received ? 'received' : 'sent',
      switch (outcome) {
        < 90 => 'paid',
        < 96 => 'failed',
        _ => 'cancelled',
      },
    ),
  };

  return {
    'id': 'txn_${index.toString().padLeft(4, '0')}',
    'name': row.$1,
    'currency': 'USD',
    'minor_units': row.$2,
    'direction': row.$3,
    'status': row.$4,
    'occurred_at': _occurredAt(index, now, random).toIso8601String(),
  };
}

/// The latest item is from the last half hour. The rest go back three a day,
/// morning, afternoon and evening, starting yesterday.
DateTime _occurredAt(int index, DateTime now, Random random) {
  if (index == 0) return now.subtract(const Duration(minutes: 25));
  final daysAgo = 1 + (index - 1) ~/ 3;
  final hour = const [17, 12, 7][(index - 1) % 3] + random.nextInt(4);
  return DateTime(
    now.year,
    now.month,
    now.day - daysAgo,
    hour,
    random.nextInt(60),
  );
}
