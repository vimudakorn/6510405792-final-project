import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:latlong2/latlong.dart';
import 'package:mobile_app/core/services/osrm_service.dart';
import 'package:mobile_app/core/theme/app_colors.dart';

/// Map widget for rider order tracking
/// Shows rider location, store location, and route between them
class RiderOrderTrackingMapWidget extends StatefulWidget {
  final LatLng? riderLocation;
  final LatLng? storeLocation;
  final bool isLoading;

  const RiderOrderTrackingMapWidget({
    super.key,
    this.riderLocation,
    this.storeLocation,
    this.isLoading = false,
  });

  @override
  State<RiderOrderTrackingMapWidget> createState() =>
      _RiderOrderTrackingMapWidgetState();
}

class _RiderOrderTrackingMapWidgetState
    extends State<RiderOrderTrackingMapWidget> {
  final MapController _mapController = MapController();
  final OSRMService _osrmService = OSRMService();
  List<LatLng>? _routePoints;
  bool _isMapReady = false;

  @override
  void initState() {
    super.initState();
    _loadRoute();
  }

  @override
  void didUpdateWidget(RiderOrderTrackingMapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final riderChanged = _latLngChanged(
      oldWidget.riderLocation,
      widget.riderLocation,
    );
    final storeChanged = _latLngChanged(
      oldWidget.storeLocation,
      widget.storeLocation,
    );
    if (riderChanged || storeChanged) {
      _loadRoute();
    }
  }

  static bool _latLngChanged(LatLng? a, LatLng? b) {
    if (a == b) return false;
    if (a == null || b == null) return true;
    return a.latitude != b.latitude || a.longitude != b.longitude;
  }

  Future<void> _loadRoute() async {
    if (widget.riderLocation == null || widget.storeLocation == null) {
      setState(() {
        _routePoints = null;
      });
      return;
    }

    try {
      final route = await _osrmService.getRoute(
        start: widget.riderLocation!,
        end: widget.storeLocation!,
      );

      if (mounted) {
        setState(() {
          _routePoints = route;
        });
        debugPrint('Route loaded: ${route?.length ?? 0} points');
        if (route != null && route.isNotEmpty && _isMapReady) {
          // Wait a bit for map to be ready before fitting bounds
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _fitBounds();
            }
          });
        }
      }
    } catch (e) {
      debugPrint('Error loading route: $e');
      // OSRM service already handles fallback internally
      // Just ensure we have some route points
      if (mounted &&
          widget.riderLocation != null &&
          widget.storeLocation != null) {
        // Create fallback straight line route
        const int numPoints = 50;
        final List<LatLng> fallbackRoute = [];
        for (int i = 0; i <= numPoints; i++) {
          final t = i / numPoints;
          final lat =
              widget.riderLocation!.latitude +
              (widget.storeLocation!.latitude -
                      widget.riderLocation!.latitude) *
                  t;
          final lon =
              widget.riderLocation!.longitude +
              (widget.storeLocation!.longitude -
                      widget.riderLocation!.longitude) *
                  t;
          fallbackRoute.add(LatLng(lat, lon));
        }
        setState(() {
          _routePoints = fallbackRoute;
        });
        if (_isMapReady) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _fitBounds();
            }
          });
        }
      }
    }
  }

  void _fitBounds() {
    if (widget.riderLocation == null ||
        widget.storeLocation == null ||
        !_isMapReady) {
      return;
    }

    try {
      final bounds = LatLngBounds(widget.riderLocation!, widget.storeLocation!);

      // Add padding
      _mapController.fitCamera(
        CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(50)),
      );
    } catch (e) {
      debugPrint('Error fitting bounds: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading || widget.riderLocation == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (widget.storeLocation == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.location_off, size: 48, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'ไม่พบตำแหน่งร้านค้า',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      );
    }

    // Calculate center point for initial view
    final centerLat =
        (widget.riderLocation!.latitude + widget.storeLocation!.latitude) / 2;
    final centerLon =
        (widget.riderLocation!.longitude + widget.storeLocation!.longitude) / 2;
    final center = LatLng(centerLat, centerLon);

    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: center,
        initialZoom: 13.0,
        minZoom: 5.0,
        maxZoom: 18.0,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.none,
        ),
        onMapReady: () {
          setState(() {
            _isMapReady = true;
          });
          // Fit bounds after map is ready
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted &&
                widget.riderLocation != null &&
                widget.storeLocation != null) {
              _fitBounds();
              // Also reload route if we have points but map wasn't ready before
              if (_routePoints == null || _routePoints!.isEmpty) {
                _loadRoute();
              }
            }
          });
        },
      ),
      children: [
        // Tile Layer
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.mobile_app',
        ),
        // Route Polyline (must be before markers to show behind them)
        if (_routePoints != null && _routePoints!.isNotEmpty)
          PolylineLayer(
            polylines: [
              Polyline(
                points: _routePoints!,
                strokeWidth: 5.0,
                color: AppColors.primary,
                borderStrokeWidth: 1.0,
                borderColor: Colors.white.withOpacity(0.5),
              ),
            ],
          ),
        // Markers
        MarkerLayer(
          markers: [
            // Rider location marker
            if (widget.riderLocation != null)
              Marker(
                point: widget.riderLocation!,
                width: 32,
                height: 32,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Iconsax.record_circle,
                    color: AppColors.primary.withOpacity(0.8),
                    size: 32,
                  ),
                ),
              ),
            // Store/customer destination marker — tip of pin at lat/lng
            if (widget.storeLocation != null)
              Marker(
                point: widget.storeLocation!,
                width: 40,
                height: 48,
                alignment: Alignment.bottomCenter,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Transform.translate(
                        // Shift icon down so the pin tip (not icon bounds) is at lat/lng
                        offset: const Offset(0, -40),
                        child: const Icon(
                          Iconsax.location,
                          color: Colors.red,
                          size: 40,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }
}
