/// Correspond à `com.isport.dto.ParticipantDto`.
class Participant {
  final int id;
  final String login;

  const Participant({
    required this.id,
    required this.login,
  });

  String get initials {
    if (login.isEmpty) return '?';
    return login.length >= 2
        ? login.substring(0, 2).toUpperCase()
        : login.toUpperCase();
  }

  factory Participant.fromJson(Map<String, dynamic> json) {
    return Participant(
      id: (json['id'] as num).toInt(),
      login: json['login'] as String? ?? '',
    );
  }
}
