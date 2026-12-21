import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../app/theme.dart';
import '../../services/geocoding_service.dart';

class PickedLocation {
  final double latitude;
  final double longitude;
  final String? placeName;

  const PickedLocation({
    required this.latitude,
    required this.longitude,
    this.placeName,
  });
}

/// Écran de sélection de localisation sur carte interactive (OpenStreetMap).
class LocationPickerScreen extends StatefulWidget {
  final double? initialLatitude;
  final double? initialLongitude;
  final String? initialQuery;

  const LocationPickerScreen({
    super.key,
    this.initialLatitude,
    this.initialLongitude,
    this.initialQuery,
  });

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  static const LatLng _defaultCenter = LatLng(36.8065, 10.1815); // Tunis par défaut

  final MapController _mapController = MapController();
  late final TextEditingController _searchCtrl;

  LatLng _selected = _defaultCenter;
  String? _resolvedName;
  bool _searching = false;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.initialQuery ?? '');
    if (widget.initialLatitude != null && widget.initialLongitude != null) {
      _selected = LatLng(widget.initialLatitude!, widget.initialLongitude!);
    } else if ((widget.initialQuery ?? '').trim().isNotEmpty) {
      _search(widget.initialQuery!);
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _search(String query) async {
    if (query.trim().isEmpty) return;
    setState(() => _searching = true);
    final result = await GeocodingService.searchPlace(query);
    if (!mounted) return;
    setState(() => _searching = false);
    if (result != null) {
      setState(() {
        _selected = result.position;
        _resolvedName = result.displayName;
      });
      _mapController.move(result.position, 14);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lieu introuvable sur la carte.')),
      );
    }
  }

  Future<void> _onTapMap(TapPosition _, LatLng point) async {
    setState(() {
      _selected = point;
      _resolvedName = null;
    });
    final name = await GeocodingService.reverseGeocode(point);
    if (mounted && name != null) {
      setState(() => _resolvedName = name);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Choisir la localisation',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    onSubmitted: _search,
                    decoration: const InputDecoration(
                      hintText: 'Rechercher une ville, stade, adresse...',
                      prefixIcon: Icon(Icons.search, color: AppColors.grey),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _searching ? null : () => _search(_searchCtrl.text),
                  child: _searching
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Chercher'),
                ),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _selected,
                    initialZoom: 13,
                    onTap: _onTapMap,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.isport.isport_mobile',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: _selected,
                          width: 44,
                          height: 44,
                          child: const Icon(
                            Icons.location_pin,
                            color: AppColors.green,
                            size: 42,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Positioned(
                  top: 10,
                  left: 14,
                  right: 14,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x1F000000),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                      child: const Text(
                        'Appuyez sur la carte pour placer le repère exact',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.dark,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppColors.white,
              border: Border(top: BorderSide(color: AppColors.cardBorder)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_resolvedName != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      _resolvedName!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.dark,
                      ),
                    ),
                  ),
                Text(
                  'Position : ${_selected.latitude.toStringAsFixed(5)}, ${_selected.longitude.toStringAsFixed(5)}',
                  style: const TextStyle(color: AppColors.grey, fontSize: 13),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop(
                      PickedLocation(
                        latitude: _selected.latitude,
                        longitude: _selected.longitude,
                        placeName: _resolvedName,
                      ),
                    );
                  },
                  icon: const Icon(Icons.check),
                  label: const Text('Confirmer cette localisation'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
