/// Correspond à `com.isport.dto.MessageDto`.
class ChatMessage {
  final int id;
  final String contenu;
  final int auteurId;
  final String auteurLogin;
  final bool organisateur;
  final String createdAt;

  const ChatMessage({
    required this.id,
    required this.contenu,
    required this.auteurId,
    required this.auteurLogin,
    required this.organisateur,
    required this.createdAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: (json['id'] as num).toInt(),
      contenu: json['contenu'] as String? ?? '',
      auteurId: (json['auteurId'] as num?)?.toInt() ?? 0,
      auteurLogin: json['auteurLogin'] as String? ?? '',
      organisateur: json['organisateur'] as bool? ?? false,
      createdAt: json['createdAt'] as String? ?? '',
    );
  }
}
