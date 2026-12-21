import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/state/auth_controller.dart';
import 'notification_bell.dart';
import 'user_pill.dart';

/// Barre supérieure commune `.topbar` (logo iSport, cloche, pastille joueur, déconnexion).
class IsportAppBar extends StatelessWidget implements PreferredSizeWidget {
  final bool showUserActions;
  final bool showBackButton;
  final String? backLabel;

  const IsportAppBar({
    super.key,
    this.showUserActions = true,
    this.showBackButton = false,
    this.backLabel,
  });

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    final user = auth.user;

    return AppBar(
      automaticallyImplyLeading: false,
      titleSpacing: 16,
      title: Row(
        children: [
          if (showBackButton) ...[
            IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: AppColors.dark),
              tooltip: backLabel ?? 'Retour',
              onPressed: () => Navigator.of(context).maybePop(),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            ),
            const SizedBox(width: 4),
          ],
          InkWell(
            onTap: () {
              if (user != null) {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRoutes.dashboard,
                  (_) => false,
                );
              } else {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRoutes.landing,
                  (_) => false,
                );
              }
            },
            borderRadius: BorderRadius.circular(6),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 2, vertical: 4),
              child: Text(
                'iSport',
                style: TextStyle(
                  color: AppColors.green,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
      actions: [
        if (showUserActions && user != null) ...[
          const NotificationBell(),
          const SizedBox(width: 8),
          UserPill(login: user.login),
          const SizedBox(width: 4),
          IconButton(
            tooltip: 'Se déconnecter',
            icon: const Icon(Icons.logout_rounded, color: AppColors.green, size: 20),
            onPressed: () async {
              final nav = Navigator.of(context);
              await auth.logout();
              nav.pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
            },
          ),
          const SizedBox(width: 6),
        ],
      ],
    );
  }
}
