import 'package:flutter/material.dart';
import '../../models/auth_response.dart';
import '../../models/user.dart';
import '../../services/api_client.dart';
import '../../services/auth_service.dart';

/// État d'authentification global (miroir exact de `frontend/src/AuthContext.jsx`).
class AuthController extends ChangeNotifier {
  final ApiClient _apiClient;
  final AuthService _authService;

  UserModel? _user;
  bool _loading = true;

  AuthController({
    ApiClient? apiClient,
    AuthService? authService,
  })  : _apiClient = apiClient ?? ApiClient.instance,
        _authService = authService ?? AuthService();

  UserModel? get user => _user;
  bool get loading => _loading;
  bool get isAuthenticated => _user != null;

  /// Vérifie au démarrage si un jeton JWT stocké est encore valide.
  Future<void> bootstrap() async {
    final token = await _apiClient.getToken();
    if (token == null || token.isEmpty) {
      _loading = false;
      notifyListeners();
      return;
    }
    try {
      _user = await _authService.me();
    } catch (_) {
      await _apiClient.clearToken();
      _user = null;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {
    final response = await _authService.login(email: email, password: password);
    await _apiClient.saveToken(response.token);
    _user = response.user;
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      await _authService.logout();
    } catch (_) {
      // Même si le serveur ne répond pas, on supprime le jeton local.
    }
    await _apiClient.clearToken();
    _user = null;
    notifyListeners();
  }

  /// Après modification du profil : nouveau jeton + utilisateur à jour.
  Future<void> updateSession(AuthResponse response) async {
    await _apiClient.saveToken(response.token);
    _user = response.user;
    notifyListeners();
  }
}

/// Fournisseur d'état `AuthController` via `InheritedNotifier`.
class AuthScope extends InheritedNotifier<AuthController> {
  const AuthScope({
    super.key,
    required AuthController controller,
    required super.child,
  }) : super(notifier: controller);

  static AuthController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AuthScope>();
    assert(scope != null, 'AuthScope introuvable dans l\'arbre de widgets.');
    return scope!.notifier!;
  }
}
