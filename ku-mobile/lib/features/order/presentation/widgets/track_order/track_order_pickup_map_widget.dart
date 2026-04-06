import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:latlong2/latlong.dart';

/// Map for pickup order: store (red pin), user location (blue pin) + accuracy circle.
class TrackOrderPickupMapWidget extends StatefulWidget {
  final LatLng? storeLocation;
  final String? storeName;
  final LatLng? userLocation;
  final double? userAccuracy;
  final bool isLoading;

  const TrackOrderPickupMapWidget({
    super.key,
    this.storeLocation,
    this.storeName,
    this.userLocation,
    this.userAccuracy,
    this.isLoading = false,
  });

  @override
  State<TrackOrderPickupMapWidget> createState() =>
      _TrackOrderPickupMapWidgetState();
}

class _TrackOrderPickupMapWidgetState extends State<TrackOrderPickupMapWidget> {
  final MapController _mapController = MapController();
  bool _isMapReady = false;

  @override
  void didUpdateWidget(TrackOrderPickupMapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final storeChanged = _latLngChanged(
      oldWidget.storeLocation,
      widget.storeLocation,
    );
    final userChanged = _latLngChanged(
      oldWidget.userLocation,
      widget.userLocation,
    );
    if ((storeChanged || userChanged) && _isMapReady) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _fitBoundsIfPossible();
      });
    }
  }

  static bool _latLngChanged(LatLng? a, LatLng? b) {
    if (a == b) return false;
    if (a == null || b == null) return true;
    return a.latitude != b.latitude || a.longitude != b.longitude;
  }

  void _fitBoundsIfPossible() {
    final store = widget.storeLocation;
    final user = widget.userLocation;
    if (store != null && user != null) {
      try {
        final bounds = LatLngBounds(store, user);
        _mapController.fitCamera(
          CameraFit.bounds(
            bounds: bounds,
            padding: const EdgeInsets.only(
              left: 60,
              right: 60,
              top: 80,
              bottom: 240,
            ),
          ),
        );
      } catch (e) {
        debugPrint('TrackOrderPickupMapWidget fitBounds: $e');
      }
    } else if (store != null || user != null) {
      final center = store ?? user!;
      try {
        _mapController.move(center, 14.0);
      } catch (e) {
        debugPrint('TrackOrderPickupMapWidget fitCenter: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final hasStore = widget.storeLocation != null;
    final hasUser = widget.userLocation != null;

    if (!hasStore && !hasUser) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.location_off, size: 48, color: Colors.grey),
            const SizedBox(height: 16),
            Text('รอตำแหน่ง', style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
      );
    }

    final center = hasStore && hasUser
        ? LatLng(
            (widget.storeLocation!.latitude + widget.userLocation!.latitude) /
                2,
            (widget.storeLocation!.longitude + widget.userLocation!.longitude) /
                2,
          )
        : (hasStore ? widget.storeLocation! : widget.userLocation!);
    const zoom = 14.0;

    final accuracyRadius =
        (widget.userAccuracy != null && widget.userAccuracy! > 0)
        ? widget.userAccuracy!
        : 30.0;

    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: center,
        initialZoom: zoom,
        minZoom: 5.0,
        maxZoom: 18.0,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.none,
        ),
        onMapReady: () {
          setState(() => _isMapReady = true);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _fitBoundsIfPossible();
          });
        },
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.mobile_app',
        ),
        // User accuracy circle (blue)
        if (hasUser)
          CircleLayer(
            circles: [
              CircleMarker(
                point: widget.userLocation!,
                useRadiusInMeter: true,
                radius: accuracyRadius,
                color: Colors.blue.withOpacity(0.3),
                borderColor: Colors.blue,
                borderStrokeWidth: 1.0,
              ),
            ],
          ),
        MarkerLayer(
          markers: [
            // Store marker (red pin + store name label above)
            if (hasStore)
              Marker(
                point: widget.storeLocation!,
                width: 120,
                height: 76,
                alignment: Alignment.bottomCenter,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(
                      Iconsax.location,
                      color: Colors.red,
                      size: 40,
                    ),
                    if ((widget.storeName ?? '').isNotEmpty)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 44,
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            constraints: const BoxConstraints(maxWidth: 100),
                            child: Text(
                              widget.storeName!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            // User marker (blue)
            if (hasUser)
              Marker(
                point: widget.userLocation!,
                width: 24,
                height: 24,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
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
