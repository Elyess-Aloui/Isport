import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

/// Configuration réseau vers le backend Spring Boot partagé avec l'application web.
///
/// Pour un téléphone physique sur le même Wi-Fi, lancez l'app avec :
/// `flutter run --dart-define=API_BASE_URL=http://192.168.X.X:8080/api`
class ApiConfig {
  ApiConfig._();

  static const String _definedUrl = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_definedUrl.isNotEmpty) {
      return _definedUrl.endsWith('/')
          ? _definedUrl.substring(0, _definedUrl.length - 1)
          : _definedUrl;
    }
    if (kIsWeb) return 'http://localhost:8080/api';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080/api';
    }
    return 'http://localhost:8080/api';
  }

  /// Origine du serveur sans le suffixe `/api` (ex: `http://10.0.2.2:8080`).
  static String get serverOrigin {
    if (baseUrl.endsWith('/api')) {
      return baseUrl.substring(0, baseUrl.length - 4);
    }
    return baseUrl;
  }

  /// Transforme une URL relative renvoyée par le backend (ex: `/api/avatars/x.jpg`)
  /// en URL absolue exploitable par `Image.network`.
  static String? resolveUrl(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    final normalized = path.startsWith('/') ? path : '/$path';
    return '$serverOrigin$normalized';
  }
}
