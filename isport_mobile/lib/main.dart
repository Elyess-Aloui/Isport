import 'package:flutter/material.dart';
import 'app/routes.dart';
import 'app/theme.dart';
import 'core/state/auth_controller.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auth/reset_password_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/events/create_event_screen.dart';
import 'screens/events/edit_event_screen.dart';
import 'screens/events/event_details_screen.dart';
import 'screens/landing/landing_screen.dart';
import 'screens/notifications/notifications_screen.dart';
import 'screens/profile/profile_screen.dart';

void main() {
  runApp(const IsportMobileApp());
}

class IsportMobileApp extends StatefulWidget {
  const IsportMobileApp({super.key});

  @override
  State<IsportMobileApp> createState() => _IsportMobileAppState();
}

class _IsportMobileAppState extends State<IsportMobileApp> {
  final AuthController _authController = AuthController();

  @override
  void initState() {
    super.initState();
    _authController.bootstrap();
  }

  @override
  void dispose() {
    _authController.dispose();
    super.dispose();
  }

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    Widget protected(Widget child) => _ProtectedRoute(child: child);

    switch (settings.name) {
      case AppRoutes.landing:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const LandingScreen(),
        );
      case AppRoutes.login:
        final args = settings.arguments as Map<String, dynamic>?;
        final registered = args?['registered'] == true;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => LoginScreen(registered: registered),
        );
      case AppRoutes.register:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const RegisterScreen(),
        );
      case AppRoutes.resetPassword:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const ResetPasswordScreen(),
        );
      case AppRoutes.dashboard:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => protected(const DashboardScreen()),
        );
      case AppRoutes.createEvent:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => protected(const CreateEventScreen()),
        );
      case AppRoutes.editEvent:
        final id = settings.arguments as int;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => protected(EditEventScreen(eventId: id)),
        );
      case AppRoutes.eventDetails:
        final id = settings.arguments as int;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => protected(EventDetailsScreen(eventId: id)),
        );
      case AppRoutes.profile:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => protected(const ProfileScreen()),
        );
      case AppRoutes.notifications:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => protected(const NotificationsScreen()),
        );
      default:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const LandingScreen(),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScope(
      controller: _authController,
      child: MaterialApp(
        title: 'iSport',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: AppRoutes.landing,
        onGenerateRoute: _onGenerateRoute,
      ),
    );
  }
}

/// Équivalent mobile de `frontend/src/components/ProtectedRoute.jsx`.
class _ProtectedRoute extends StatelessWidget {
  final Widget child;

  const _ProtectedRoute({required this.child});

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    if (auth.loading) {
      return const Scaffold(
        body: Center(
          child: Text('Chargement...', style: TextStyle(color: AppColors.grey)),
        ),
      );
    }
    if (!auth.isAuthenticated) {
      return const LoginScreen();
    }
    return child;
  }
}
