import '../../../../core/formatters/money.dart';

enum ActivityStatus { paid, pending, failed, cancelled }

class ActivityItem {
  const ActivityItem({
    required this.id,
    required this.name,
    required this.amount,
    required this.received,
    required this.status,
    required this.occurredAt,
  });

  final String id;

  /// The person or payee on the other side.
  final String name;
  final Money amount;

  /// Money in, rather than out.
  final bool received;
  final ActivityStatus status;
  final DateTime occurredAt;

  /// Up to two letters to stand in for a photo: "TM", or "ZE" for one word.
  String get initials {
    final words = name.split(' ').where((word) => word.isNotEmpty).toList();
    final letters = words.length > 1
        ? words.first[0] + words.last[0]
        : name.substring(0, name.length < 2 ? name.length : 2);
    return letters.toUpperCase();
  }
}
