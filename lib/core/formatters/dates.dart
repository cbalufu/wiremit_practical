const _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// "08:12".
String formatTime(DateTime time) =>
    '${time.hour.toString().padLeft(2, '0')}:'
    '${time.minute.toString().padLeft(2, '0')}';

/// "Today, 08:12", "Yesterday", "Monday", "3 Nov" or "3 Nov 2025": only as
/// much as it takes to place the day.
String formatDay(DateTime day, {required DateTime now}) {
  // Compared in UTC, where every day is 24 hours long.
  final daysAgo = DateTime.utc(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime.utc(day.year, day.month, day.day)).inDays;

  if (daysAgo == 0) return 'Today, ${formatTime(day)}';
  if (daysAgo == 1) return 'Yesterday';
  if (daysAgo > 1 && daysAgo < 7) return _weekdays[day.weekday - 1];
  final date = '${day.day} ${_months[day.month - 1]}';
  return day.year == now.year ? date : '$date ${day.year}';
}

String greetingAt(DateTime now) => switch (now.hour) {
  >= 5 && < 12 => 'Good morning',
  >= 12 && < 17 => 'Good afternoon',
  _ => 'Good evening',
};
