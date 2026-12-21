/// Correspond à `com.isport.dto.ProfileStatsDto`.
class ProfileStats {
  final int eventsCreated;
  final int eventsJoined;
  final int upcomingEvents;
  final int pastEvents;
  final int messagesSent;

  const ProfileStats({
    required this.eventsCreated,
    required this.eventsJoined,
    required this.upcomingEvents,
    required this.pastEvents,
    required this.messagesSent,
  });

  factory ProfileStats.fromJson(Map<String, dynamic> json) {
    return ProfileStats(
      eventsCreated: (json['eventsCreated'] as num?)?.toInt() ?? 0,
      eventsJoined: (json['eventsJoined'] as num?)?.toInt() ?? 0,
      upcomingEvents: (json['upcomingEvents'] as num?)?.toInt() ?? 0,
      pastEvents: (json['pastEvents'] as num?)?.toInt() ?? 0,
      messagesSent: (json['messagesSent'] as num?)?.toInt() ?? 0,
    );
  }
}
