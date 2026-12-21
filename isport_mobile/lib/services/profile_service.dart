import '../models/auth_response.dart';
import '../models/history_item.dart';
import '../models/profile.dart';
import '../models/profile_stats.dart';
import 'api_client.dart';

/// Service du profil utilisateur (US-18 à US-22).
class ProfileService {
  final ApiClient _client;

  ProfileService({ApiClient? client}) : _client = client ?? ApiClient.instance;

  Future<ProfileModel> getProfile() async {
    final data = await _client.get('/profile');
    return ProfileModel.fromJson(data as Map<String, dynamic>);
  }

  Future<AuthResponse> updateProfile({
    required String login,
    required String email,
  }) async {
    final data = await _client.put('/profile', {
      'login': login.trim(),
      'email': email.trim(),
    });
    return AuthResponse.fromJson(data as Map<String, dynamic>);
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    await _client.put('/profile/password', {
      'currentPassword': currentPassword,
      'newPassword': newPassword,
      'confirmPassword': confirmPassword,
    });
  }

  Future<ProfileStats> getStats() async {
    final data = await _client.get('/profile/stats');
    return ProfileStats.fromJson(data as Map<String, dynamic>);
  }

  Future<List<HistoryItem>> getHistory() async {
    final data = await _client.get('/profile/history') as List<dynamic>;
    return data
        .map((h) => HistoryItem.fromJson(h as Map<String, dynamic>))
        .toList();
  }

  Future<ProfileModel> uploadPhoto({
    required List<int> bytes,
    required String filename,
  }) async {
    final data = await _client.uploadBytes(
      '/profile/photo',
      bytes: bytes,
      filename: filename,
      fieldName: 'file',
    );
    return ProfileModel.fromJson(data as Map<String, dynamic>);
  }

  Future<ProfileModel> removePhoto() async {
    final data = await _client.delete('/profile/photo');
    return ProfileModel.fromJson(data as Map<String, dynamic>);
  }
}
