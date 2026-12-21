import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/constants/sport_constants.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/notification_item.dart';
import '../../services/notification_service.dart';
import '../../widgets/common/alert_banner.dart';
import '../../widgets/common/isport_app_bar.dart';
import '../../widgets/common/status_badge.dart';

/// US-16 : liste de mes notifications (miroir de `frontend/src/pages/Notifications.jsx`).
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final NotificationService _service = NotificationService();
  List<NotificationItem>? _items;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await _service.getNotifications();
      if (mounted) {
        setState(() {
          _items = data;
          _error = null;
        });
      }
    } catch (err) {
      if (mounted) setState(() => _error = err.toString());
    }
  }

  Future<void> _openNotification(NotificationItem n) async {
    if (!n.lu) {
      try {
        await _service.markRead(n.id);
      } catch (_) {
        // pas bloquant comme sur le web
      }
    }
    if (!mounted) return;
    await Navigator.of(context).pushNamed(
      AppRoutes.eventDetails,
      arguments: n.eventId,
    );
    if (mounted) _load();
  }

  Future<void> _readAll() async {
    setState(() => _error = null);
    try {
      await _service.markAllRead();
      await _load();
    } catch (err) {
      if (mounted) setState(() => _error = err.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final unread = _items?.where((n) => !n.lu).length ?? 0;

    return Scaffold(
      appBar: const IsportAppBar(),
      body: RefreshIndicator(
        color: AppColors.green,
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 36),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back, size: 18),
                label: const Text('Retour aux événements'),
              ),
            ),
            const SizedBox(height: 18),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 10,
              children: [
                const Text(
                  'Notifications',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: AppColors.dark,
                  ),
                ),
                if (unread > 0)
                  OutlinedButton(
                    onPressed: _readAll,
                    child: Text('Tout marquer comme lu ($unread)'),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            if (_error != null) AlertBanner.error(_error!),
            if (_items == null && _error == null)
              const Text('Chargement...',
                  style: TextStyle(color: AppColors.grey)),
            if (_items != null && _items!.isEmpty)
              const Text(
                'Aucune notification pour le moment.',
                style: TextStyle(color: AppColors.grey),
              ),
            if (_items != null && _items!.isNotEmpty)
              ..._items!.map(
                (n) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    onTap: () => _openNotification(n),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: n.lu ? AppColors.white : AppColors.unreadBg,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x140E2A1F),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            margin: const EdgeInsets.only(top: 6, right: 12),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color:
                                  n.lu ? Colors.transparent : AppColors.green,
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                StatusBadge(
                                  label: SportConstants.labelNotifType(n.type),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  n.message,
                                  style: TextStyle(
                                    color: AppColors.dark,
                                    fontWeight: n.lu
                                        ? FontWeight.w500
                                        : FontWeight.w700,
                                    fontSize: 14.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  DateFormatter.mediumDateTime(n.createdAt),
                                  style: const TextStyle(
                                    color: AppColors.grey,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
