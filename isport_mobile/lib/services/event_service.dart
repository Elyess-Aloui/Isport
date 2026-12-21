import '../models/participant.dart';
import '../models/sport_event.dart';
import 'api_client.dart';

/// Service de gestion des événements et participations (US-05 à US-07, US-12, US-13).
class EventService {
  final ApiClient _client;

  EventService({ApiClient? client}) : _client = client ?? ApiClient.instance;

  Future<List<SportEvent>> listEvents() async {
    final data = await _client.get('/events') as List<dynamic>;
    return data
        .map((e) => SportEvent.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<SportEvent>> myEvents() async {
    final data = await _client.get('/events/mine') as List<dynamic>;
    return data
        .map((e) => SportEvent.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<SportEvent> getEvent(int id) async {
    final data = await _client.get('/events/$id');
    return SportEvent.fromJson(data as Map<String, dynamic>);
  }

  Future<SportEvent> createEvent(Map<String, dynamic> payload) async {
    final data = await _client.post('/events', payload);
    return SportEvent.fromJson(data as Map<String, dynamic>);
  }

  Future<SportEvent> updateEvent(int id, Map<String, dynamic> payload) async {
    final data = await _client.put('/events/$id', payload);
    return SportEvent.fromJson(data as Map<String, dynamic>);
  }

  Future<SportEvent> cancelEvent(int id) async {
    final data = await _client.patch('/events/$id/cancel');
    return SportEvent.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deleteEvent(int id) async {
    await _client.delete('/events/$id');
  }

  Future<SportEvent> joinEvent(int id) async {
    final data = await _client.post('/events/$id/join');
    return SportEvent.fromJson(data as Map<String, dynamic>);
  }

  Future<SportEvent> leaveEvent(int id) async {
    final data = await _client.delete('/events/$id/join');
    return SportEvent.fromJson(data as Map<String, dynamic>);
  }

  Future<List<Participant>> getParticipants(int id) async {
    final data = await _client.get('/events/$id/participants') as List<dynamic>;
    return data
        .map((p) => Participant.fromJson(p as Map<String, dynamic>))
        .toList();
  }
}
