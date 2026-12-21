import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class GeocodingResult {
  final LatLng position;
  final String displayName;

  const GeocodingResult({
    required this.position,
    required this.displayName,
  });
}

/// Géocodage gratuit via OpenStreetMap Nominatim (sans clé API).
class GeocodingService {
  GeocodingService._();

  static const _headers = {
    'Accept': 'application/json',
    'User-Agent': 'iSport-Mobile/1.0',
  };

  static Future<GeocodingResult?> searchPlace(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return null;
    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
        'q': trimmed,
        'format': 'json',
        'limit': '1',
        'accept-language': 'fr',
      });
      final res = await http
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 6));
      if (res.statusCode != 200) return null;
      final list = jsonDecode(utf8.decode(res.bodyBytes)) as List<dynamic>;
      if (list.isEmpty) return null;
      final first = list.first as Map<String, dynamic>;
      final lat = double.tryParse('${first['lat']}');
      final lon = double.tryParse('${first['lon']}');
      if (lat == null || lon == null) return null;
      return GeocodingResult(
        position: LatLng(lat, lon),
        displayName: first['display_name'] as String? ?? trimmed,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<String?> reverseGeocode(LatLng point) async {
    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
        'lat': '${point.latitude}',
        'lon': '${point.longitude}',
        'format': 'json',
        'accept-language': 'fr',
      });
      final res = await http
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 6));
      if (res.statusCode != 200) return null;
      final data =
          jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      final address = data['address'] as Map<String, dynamic>?;
      if (address != null) {
        final parts = <String>[
          if (address['road'] != null) address['road'].toString(),
          if (address['city'] != null)
            address['city'].toString()
          else if (address['town'] != null)
            address['town'].toString()
          else if (address['village'] != null)
            address['village'].toString(),
        ];
        if (parts.isNotEmpty) return parts.join(', ');
      }
      return data['display_name'] as String?;
    } catch (_) {
      return null;
    }
  }
}
