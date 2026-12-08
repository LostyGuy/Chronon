/// One entry of the updates feed.
///
/// Field names follow the backend `notifications` table
/// (notification_id, event_id, message, destination, created_by, created_at).
class ScheduleUpdate {
  const ScheduleUpdate({
    required this.id,
    required this.eventId,
    required this.message,
    required this.createdBy,
    required this.createdAt,
    this.destination = const {},
  });

  final int id;
  final int eventId;
  final String message;
  final int createdBy;
  final DateTime createdAt;

  /// Raw JSON describing who was notified.
  final Map<String, dynamic> destination;

  factory ScheduleUpdate.fromJson(Map<String, dynamic> json) {
    final destination = json['destination'];
    return ScheduleUpdate(
      id: (json['notification_id'] as num).toInt(),
      eventId: (json['event_id'] as num).toInt(),
      message: json['message'] as String,
      createdBy: (json['created_by'] as num).toInt(),
      createdAt: DateTime.parse(json['created_at'] as String),
      destination: destination is Map
          ? Map<String, dynamic>.from(destination)
          : const {},
    );
  }

  /// Short description of [destination] for the "Sent to" column. Lists show
  /// their length ("group_ids: 2"), other values are shown as they are.
  String get audience {
    if (destination.isEmpty) return '-';
    return destination.entries
        .map((e) => e.value is List
            ? '${e.key}: ${(e.value as List).length}'
            : '${e.key}: ${e.value}')
        .join(', ');
  }
}
