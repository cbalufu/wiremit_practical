import 'package:flutter_test/flutter_test.dart';
import 'package:wire/core/formatters/dates.dart';
import 'package:wire/core/formatters/money.dart';

void main() {
  group('Money', () {
    for (final (minorUnits, expected) in [
      (0, 'USD 0.00'),
      (5, 'USD 0.05'),
      (99999, 'USD 999.99'),
      (124050, 'USD 1,240.50'),
      (123456789050, 'USD 1,234,567,890.50'),
      (-4500, 'USD -45.00'),
    ]) {
      test('$minorUnits reads $expected', () {
        expect('${Money(currency: 'USD', minorUnits: minorUnits)}', expected);
      });
    }
  });

  group('formatDay', () {
    final now = DateTime(2026, 1, 8, 9, 30);

    for (final (day, expected) in [
      (DateTime(2026, 1, 8, 8, 12), 'Today, 08:12'),
      (DateTime(2026, 1, 7, 23, 59), 'Yesterday'),
      (DateTime(2026, 1, 2, 8), 'Friday'),
      (DateTime(2026, 1, 1, 8), '1 Jan'),
      (DateTime(2025, 12, 30, 8), '30 Dec 2025'),
    ]) {
      test('$day reads $expected', () {
        expect(formatDay(day, now: now), expected);
      });
    }
  });

  test('the greeting follows the time of day', () {
    String at(int hour) => greetingAt(DateTime(2026, 1, 8, hour));

    expect(at(4), 'Good evening');
    expect(at(5), 'Good morning');
    expect(at(12), 'Good afternoon');
    expect(at(17), 'Good evening');
  });
}
