import '../models/auth_response.dart';
import '../models/user.dart';
import 'api_client.dart';

/// Service d'authentification (US-01 à US-04 + réinitialisation mot de passe).
class AuthService {
  final ApiClient _client;

  AuthService({ApiClient? client}) : _client = client ?? ApiClient.instance;

  Future<UserModel> register({
    required String login,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final data = await _client.post('/auth/register', {
      'login': login.trim(),
      'email': email.trim(),
      'password': password,
      'confirmPassword': confirmPassword,
    });
    return UserModel.fromJson(data as Map<String, dynamic>);
  }

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final data = await _client.post('/auth/login', {
      'email': email.trim(),
      'password': password,
    });
    return AuthResponse.fromJson(data as Map<String, dynamic>);
  }

  Future<UserModel> me() async {
    final data = await _client.get('/auth/me');
    return UserModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> logout() async {
    await _client.post('/auth/logout');
  }

  Future<void> forgotPassword(String email) async {
    await _client.post('/auth/forgot-password', {'email': email.trim()});
  }

  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    await _client.post('/auth/reset-password', {
      'token': token.trim(),
      'newPassword': newPassword,
    });
  }
}
