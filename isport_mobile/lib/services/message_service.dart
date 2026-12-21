import '../models/chat_message.dart';
import 'api_client.dart';

/// Service de discussion dans un événement (SCRUM1-17).
class MessageService {
  final ApiClient _client;

  MessageService({ApiClient? client}) : _client = client ?? ApiClient.instance;

  Future<List<ChatMessage>> getMessages(int eventId) async {
    final data =
        await _client.get('/events/$eventId/messages') as List<dynamic>;
    return data
        .map((m) => ChatMessage.fromJson(m as Map<String, dynamic>))
        .toList();
  }

  Future<ChatMessage> sendMessage(int eventId, String contenu) async {
    final data = await _client.post('/events/$eventId/messages', {
      'contenu': contenu,
    });
    return ChatMessage.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deleteMessage(int eventId, int messageId) async {
    await _client.delete('/events/$eventId/messages/$messageId');
  }
}
