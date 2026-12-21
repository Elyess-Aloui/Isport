import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../core/errors/api_exception.dart';

/// Client HTTP centralisé vers le backend Spring Boot (`/api`).
/// Équivalent mobile de `frontend/src/api.js`.
class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  static const String _tokenKey = 'isport_token';
  static const Duration _timeout = Duration(seconds: 15);

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  Future<Map<String, String>> _headers({bool json = true}) async {
    final token = await getToken();
    return {
      if (json) 'Content-Type': 'application/json; charset=UTF-8',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Uri _uri(String path) => Uri.parse('${ApiConfig.baseUrl}$path');

  Future<dynamic> get(String path) => _send('GET', path);

  Future<dynamic> post(String path, [Map<String, dynamic>? body]) =>
      _send('POST', path, body: body);

  Future<dynamic> put(String path, [Map<String, dynamic>? body]) =>
      _send('PUT', path, body: body);

  Future<dynamic> patch(String path, [Map<String, dynamic>? body]) =>
      _send('PATCH', path, body: body);

  Future<dynamic> delete(String path) => _send('DELETE', path);

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    try {
      final headers = await _headers();
      final uri = _uri(path);
      final encoded = body != null ? jsonEncode(body) : null;

      late final http.Response res;
      switch (method) {
        case 'GET':
          res = await http.get(uri, headers: headers).timeout(_timeout);
          break;
        case 'POST':
          res = await http
              .post(uri, headers: headers, body: encoded)
              .timeout(_timeout);
          break;
        case 'PUT':
          res = await http
              .put(uri, headers: headers, body: encoded)
              .timeout(_timeout);
          break;
        case 'PATCH':
          res = await http
              .patch(uri, headers: headers, body: encoded)
              .timeout(_timeout);
          break;
        case 'DELETE':
          res = await http.delete(uri, headers: headers).timeout(_timeout);
          break;
        default:
          throw ApiException('Méthode HTTP non supportée : $method');
      }

      return _handleResponse(res);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        'Le serveur met trop de temps à répondre. Vérifiez que le backend est démarré.',
      );
    } catch (_) {
      throw ApiException(
        'Impossible de joindre le serveur (${ApiConfig.baseUrl}).',
      );
    }
  }

  /// Upload multipart (ex : `/profile/photo`).
  Future<dynamic> uploadBytes(
    String path, {
    required List<int> bytes,
    required String filename,
    String fieldName = 'file',
    String? contentType,
  }) async {
    try {
      final req = http.MultipartRequest('POST', _uri(path));
      final headers = await _headers(json: false);
      req.headers.addAll(headers);
      req.files.add(
        http.MultipartFile.fromBytes(fieldName, bytes, filename: filename),
      );
      final streamed = await req.send().timeout(_timeout);
      final res = await http.Response.fromStream(streamed);
      return _handleResponse(res);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        'Le serveur met trop de temps à répondre. Vérifiez que le backend est démarré.',
      );
    } catch (_) {
      throw ApiException(
        'Impossible de joindre le serveur (${ApiConfig.baseUrl}).',
      );
    }
  }

  dynamic _handleResponse(http.Response res) {
    if (res.statusCode == 204) return null;

    final raw = res.bodyBytes.isEmpty ? '' : utf8.decode(res.bodyBytes);
    dynamic data;
    if (raw.isNotEmpty) {
      try {
        data = jsonDecode(raw);
      } catch (_) {
        data = null;
      }
    }

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return data;
    }

    final map = data is Map<String, dynamic> ? data : <String, dynamic>{};
    final message = (map['message'] as String?)?.isNotEmpty == true
        ? map['message'] as String
        : 'Une erreur est survenue';

    final rawErrors = map['errors'];
    final errors = <String, String>{};
    if (rawErrors is Map) {
      rawErrors.forEach((key, value) {
        if (value != null) errors[key.toString()] = value.toString();
      });
    }

    throw ApiException(message, status: res.statusCode, errors: errors);
  }
}
