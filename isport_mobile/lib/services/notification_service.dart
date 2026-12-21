import 'package:flutter/foundation.dart';
import '../models/notification_item.dart';
import 'api_client.dart';

/// Service des notifications (US-16, US-17).
class NotificationService {
  final ApiClient _client;

  /// Notifie la cloche quand le statut de lecture change (équivalent à
  /// l'événement DOM `notifications-changed` côté web).
  static final ValueNotifier<int> changes = ValueNotifier<int>(0);

  NotificationService({ApiClient? client})
      : _client = client ?? ApiClient.instance;

  static void notifyChanged() {
    changes.value++;
  }

  Future<List<NotificationItem>> getNotifications() async {
    final data = await _client.get('/notifications') as List<dynamic>;
    return data
        .map((n) => NotificationItem.fromJson(n as Map<String, dynamic>))
        .toList();
  }

  Future<int> getUnreadCount() async {
    final data =
        await _client.get('/notifications/unread-count') as Map<String, dynamic>;
    return (data['count'] as num?)?.toInt() ?? 0;
  }

  Future<void> markRead(int id) async {
    await _client.patch('/notifications/$id/read');
    notifyChanged();
  }

  Future<void> markAllRead() async {
    await _client.patch('/notifications/read-all');
    notifyChanged();
  }
}
