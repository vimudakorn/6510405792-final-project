import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:latlong2/latlong.dart';
import 'package:mobile_app/core/theme/app_colors.dart';

/// Map for customer track order (delivering): rider and customer markers only, no route.
class TrackOrderMapWidget extends StatefulWidget {
  final LatLng? riderLocation;
  final LatLng? customerLocation;
  final bool isLoading;

  const TrackOrderMapWidget({
    super.key,
    this.riderLocation,
    this.customerLocation,
    this.isLoading = false,
  });

  @override
  State<TrackOrderMapWidget> createState() => _TrackOrderMapWidgetState();
}

class _TrackOrderMapWidgetState extends State<TrackOrderMapWidget> {
  final MapController _mapController = MapController();
  bool _isMapReady = false;

  @override
  void didUpdateWidget(TrackOrderMapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final riderChanged = _latLngChanged(
      oldWidget.riderLocation,
      widget.riderLocation,
    );
    final customerChanged = _latLngChanged(
      oldWidget.customerLocation,
      widget.customerLocation,
    );
    if ((riderChanged || customerChanged) && _isMapReady) {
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

  /// Focus and zoom the map so both rider and delivery address are visible;
  /// same logic as TrackOrderPickupMapWidget.
  void _fitBoundsIfPossible() {
    final rider = widget.riderLocation;
    final customer = widget.customerLocation;
    if (rider != null && customer != null) {
      try {
        final bounds = LatLngBounds(rider, customer);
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
        debugPrint('TrackOrderMapWidget fitBounds: $e');
      }
    } else if (rider != null || customer != null) {
      final center = rider ?? customer!;
      try {
        _mapController.move(center, 14.0);
      } catch (e) {
        debugPrint('TrackOrderMapWidget fitCenter: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final hasRider = widget.riderLocation != null;
    final hasCustomer = widget.customerLocation != null;
    if (!hasRider && !hasCustomer) {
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

    final center = hasRider && hasCustomer
        ? LatLng(
            (widget.riderLocation!.latitude +
                    widget.customerLocation!.latitude) /
                2,
            (widget.riderLocation!.longitude +
                    widget.customerLocation!.longitude) /
                2,
          )
        : (hasRider ? widget.riderLocation! : widget.customerLocation!);
    const zoom = 13.0;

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
        MarkerLayer(
          markers: [
            if (hasRider)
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
            if (hasCustomer)
              Marker(
                point: widget.customerLocation!,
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
