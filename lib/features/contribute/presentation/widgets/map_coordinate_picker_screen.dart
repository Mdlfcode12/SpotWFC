import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:spot_wfc/core/constants/app_colors.dart';
import 'package:spot_wfc/features/explore/presentation/providers/explore_providers.dart';
import 'package:spot_wfc/features/explore/presentation/providers/location_providers.dart';

/// Full-screen OpenStreetMap coordinate picker returning `(lat, lng)`.
class MapCoordinatePickerScreen extends ConsumerStatefulWidget {
  const MapCoordinatePickerScreen({
    super.key,
    required this.initialLat,
    required this.initialLng,
  });

  final double initialLat;
  final double initialLng;

  @override
  ConsumerState<MapCoordinatePickerScreen> createState() =>
      _MapCoordinatePickerScreenState();
}

class _MapCoordinatePickerScreenState
    extends ConsumerState<MapCoordinatePickerScreen> {
  late final MapController _mapController;
  late LatLng _selectedPoint;
  bool _isLocating = false;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _selectedPoint = LatLng(widget.initialLat, widget.initialLng);
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _moveToGps() async {
    setState(() => _isLocating = true);
    final result = await ref
        .read(locationServiceProvider)
        .requestCurrentLocation();
    if (!mounted) {
      return;
    }
    setState(() => _isLocating = false);

    final location = result.location;
    if (result.isGranted && location != null) {
      final point = LatLng(location.lat, location.lng);
      setState(() => _selectedPoint = point);
      _mapController.move(point, 16);
      return;
    }

    final message = result.message;
    if (message != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final enableTiles = ref.watch(enableMapTilesProvider);
    final tileStyle = ref.watch(mapTileStyleProvider);
    final latText = _selectedPoint.latitude.toStringAsFixed(5);
    final lngText = _selectedPoint.longitude.toStringAsFixed(5);

    return Scaffold(
      appBar: AppBar(title: const Text('Pilih Titik Lokasi Kafe')),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _selectedPoint,
              initialZoom: 15,
              minZoom: 5,
              maxZoom: 19,
              onPositionChanged: (camera, _) {
                final center = camera.center;
                if (center.latitude != _selectedPoint.latitude ||
                    center.longitude != _selectedPoint.longitude) {
                  setState(() => _selectedPoint = center);
                }
              },
            ),
            children: [
              if (enableTiles)
                TileLayer(
                  urlTemplate: tileStyle.urlTemplate,
                  userAgentPackageName: 'com.spotwfc.app',
                )
              else
                const ColoredBox(color: Color(0xFFE8ECE9)),
            ],
          ),
          // Fixed center pin indicator.
          IgnorePointer(
            child: Center(
              child: Transform.translate(
                offset: const Offset(0, -20),
                child: const Icon(
                  Icons.location_on_rounded,
                  size: 46,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          Positioned(
            top: 12,
            right: 12,
            child: FloatingActionButton.small(
              heroTag: 'picker-gps-fab',
              backgroundColor: AppColors.surface,
              foregroundColor: AppColors.primary,
              tooltip: 'Gunakan GPS Saya',
              onPressed: _isLocating ? null : _moveToGps,
              child: _isLocating
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.my_location_rounded),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: SafeArea(
              child: Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Geser peta hingga pin tepat di lokasi kafe',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$latText, $lngText',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: FilledButton.icon(
                          onPressed: () {
                            Navigator.of(context).pop((
                              lat: _selectedPoint.latitude,
                              lng: _selectedPoint.longitude,
                            ));
                          },
                          icon: const Icon(Icons.check_rounded),
                          label: const Text('Pilih Titik Ini'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
