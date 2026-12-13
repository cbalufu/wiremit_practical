import '../../../../core/formatters/money.dart';
import '../domain/activity_item.dart';

/// One activity item, as the API sends it.
class ActivityDto {
  const ActivityDto({
    required this.id,
    required this.name,
    required this.currency,
    required this.minorUnits,
    required this.direction,
    required this.status,
    required this.occurredAt,
  });

  factory ActivityDto.fromJson(Map<String, Object?> json) => ActivityDto(
    id: json['id']! as String,
    name: json['name']! as String,
    currency: json['currency']! as String,
    minorUnits: json['minor_units']! as int,
    direction: json['direction']! as String,
    status: json['status']! as String,
    occurredAt: json['occurred_at']! as String,
  );

  final String id;
  final String name;
  final String currency;
  final int minorUnits;
  final String direction;
  final String status;
  final String occurredAt;

  ActivityItem toDomain() => ActivityItem(
    id: id,
    name: name,
    amount: Money(currency: currency, minorUnits: minorUnits),
    received: direction == 'received',
    status: switch (status) {
      'paid' => ActivityStatus.paid,
      'failed' => ActivityStatus.failed,
      'cancelled' => ActivityStatus.cancelled,
      // Never claim an unknown payment went through.
      _ => ActivityStatus.pending,
    },
    occurredAt: DateTime.parse(occurredAt).toLocal(),
  );
}
