/// Correspond à `com.isport.dto.NotificationDto`.
class NotificationItem {
  final int id;
  final String type;
  final String message;
  final bool lu;
  final String createdAt;
  final int eventId;

  const NotificationItem({
    required this.id,
    required this.type,
    required this.message,
    required this.lu,
    required this.createdAt,
    required this.eventId,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: (json['id'] as num).toInt(),
      type: json['type'] as String? ?? '',
      message: json['message'] as String? ?? '',
      lu: json['lu'] as bool? ?? false,
      createdAt: json['createdAt'] as String? ?? '',
      eventId: (json['eventId'] as num?)?.toInt() ?? 0,
    );
  }
}
