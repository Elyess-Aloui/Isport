import 'dart:async';
import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../services/notification_service.dart';

/// Cloche avec compteur de notifications non lues (miroir de `NotificationBell.jsx`).
/// Rafraîchie toutes les 30 secondes et à chaque changement dans Notifications.
class NotificationBell extends StatefulWidget {
  const NotificationBell({super.key});

  @override
  State<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<NotificationBell> {
  final NotificationService _service = NotificationService();
  Timer? _timer;
  int _count = 0;

  @override
  void initState() {
    super.initState();
    _load();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _load());
    NotificationService.changes.addListener(_load);
  }

  @override
  void dispose() {
    _timer?.cancel();
    NotificationService.changes.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final count = await _service.getUnreadCount();
      if (mounted) setState(() => _count = count);
    } catch (_) {
      // silencieux comme dans l'app web
    }
  }

  @override
  Widget build(BuildContext context) {
    final badgeText = _count > 99 ? '99+' : '$_count';
    return Semantics(
      label: 'Notifications, $_count non lue(s)',
      button: true,
      child: InkWell(
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.notifications),
        borderRadius: BorderRadius.circular(999),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: AppColors.softGreen,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.notifications_none_rounded,
                  size: 20,
                  color: AppColors.green,
                ),
              ),
              if (_count > 0)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: AppColors.notifRed,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      badgeText,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
