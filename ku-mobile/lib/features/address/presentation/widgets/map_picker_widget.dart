import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:mobile_app/core/theme/app_colors.dart';

class MapPickerWidget extends StatefulWidget {
  final LatLng? initialLocation;
  final Function(LatLng) onLocationSelected;
  final bool showCurrentLocationButton;
  final VoidCallback? onCurrentLocationRequested;
  final LatLng? currentLocation;
  final double? currentLocationAccuracy;

  const MapPickerWidget({
    super.key,
    this.initialLocation,
    required this.onLocationSelected,
    this.showCurrentLocationButton = true,
    this.onCurrentLocationRequested,
    this.currentLocation,
    this.currentLocationAccuracy,
  });

  @override
  State<MapPickerWidget> createState() => _MapPickerWidgetState();
}

class _MapPickerWidgetState extends State<MapPickerWidget> {
  final MapController _mapController = MapController();
  LatLng? _selectedLocation;
  LatLng? _currentLocation;
  Timer? _updateTimer;
  double _currentZoom = 19.0;

  // Zoom level constants
  static const double _minZoom = 5.0;
  static const double _maxZoom = 40.0;
  static const double _initialZoom = 19.0;

  @override
  void initState() {
    super.initState();
    _selectedLocation =
        widget.initialLocation ??
        const LatLng(13.7563, 100.5018); // Default to Bangkok
    _currentZoom = _initialZoom;

    // Move map to initial location after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_selectedLocation != null) {
        _mapController.move(_selectedLocation!, _currentZoom);
      }
      // Listen to camera changes
      _mapController.mapEventStream.listen(_onMapEvent);
    });
  }

  @override
  void didUpdateWidget(MapPickerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Update location when initialLocation changes
    if (widget.initialLocation != oldWidget.initialLocation) {
      if (widget.initialLocation != null) {
        _selectedLocation = widget.initialLocation;
        // Use current zoom level instead of resetting to 15.0
        _mapController.move(widget.initialLocation!, _currentZoom);
      }
    }
  }

  void _onMapEvent(MapEvent event) {
    // Update zoom level from camera
    _currentZoom = _mapController.camera.zoom;

    // Update location when map movement ends
    if (event is MapEventMoveEnd) {
      _updateLocationFromCenter();
    }
  }

  void _updateLocationFromCenter() {
    // Cancel previous timer
    _updateTimer?.cancel();

    // Debounce updates to avoid too many calls
    _updateTimer = Timer(const Duration(milliseconds: 100), () {
      if (mounted) {
        final center = _mapController.camera.center;
        // Update internal state without rebuilding the map
        _selectedLocation = center;
        // Only notify parent, don't rebuild this widget
        widget.onLocationSelected(center);
      }
    });
  }

  void _moveToCurrentLocation() {
    // If callback is provided, use it (parent will handle getting current location)
    if (widget.onCurrentLocationRequested != null) {
      widget.onCurrentLocationRequested!();
    } else if (_currentLocation != null) {
      // Fallback to old behavior if no callback
      _mapController.move(_currentLocation!, _currentZoom);
      setState(() {
        _selectedLocation = _currentLocation;
      });
      widget.onLocationSelected(_currentLocation!);
    }
  }

  void _zoomIn() {
    final newZoom = (_currentZoom + 1).clamp(_minZoom, _maxZoom);
    _mapController.move(_mapController.camera.center, newZoom);
    _currentZoom = newZoom;
  }

  void _zoomOut() {
    final newZoom = (_currentZoom - 1).clamp(_minZoom, _maxZoom);
    _mapController.move(_mapController.camera.center, newZoom);
    _currentZoom = newZoom;
  }

  @override
  Widget build(BuildContext context) {
    // Debug: Check if currentLocation is available
    final hasCurrentLocation = widget.currentLocation != null;
    final radius =
        widget.currentLocationAccuracy != null &&
            widget.currentLocationAccuracy! > 0
        ? widget.currentLocationAccuracy!
        : 30.0;

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _selectedLocation!,
            initialZoom: _initialZoom,
            minZoom: _minZoom,
            maxZoom: _maxZoom,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.mobile_app',
            ),
            // Current location circle (accuracy radius - GPS error margin)
            if (hasCurrentLocation)
              CircleLayer(
                circles: [
                  CircleMarker(
                    point: widget.currentLocation!,
                    // Use accuracy from GPS if available, otherwise use default 200m
                    // useRadiusInMeter: true makes radius in meters instead of pixels
                    useRadiusInMeter: true,
                    radius: radius,
                    color: Colors.blue.withOpacity(0.3),
                    borderColor: Colors.blue,
                    borderStrokeWidth: 1.0,
                  ),
                ],
              ),
            // Current location marker
            if (widget.currentLocation != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: widget.currentLocation!,
                    width: 15,
                    height: 15,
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
        ),
        // Center marker (always visible at center of map)
        // Anchor point is at bottom center of the icon
        Center(
          child: Transform.translate(
            offset: const Offset(
              0,
              -20,
            ), // Move icon up by half its height (40/2 = 20)
            child: const Icon(Icons.place, color: Colors.red, size: 40),
          ),
        ),
        // Zoom controls
        Positioned(
          top: 20,
          right: 20,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FloatingActionButton(
                mini: true,
                heroTag: 'zoom_in',
                onPressed: _zoomIn,
                backgroundColor: AppColors.white,
                foregroundColor: AppColors.primaryTextLight,
                child: const Icon(Icons.add),
              ),
              const SizedBox(height: 8),
              FloatingActionButton(
                mini: true,
                heroTag: 'zoom_out',
                onPressed: _zoomOut,
                backgroundColor: AppColors.white,
                foregroundColor: AppColors.primaryTextLight,
                child: const Icon(Icons.remove),
              ),
            ],
          ),
        ),
        // Current location button
        if (widget.showCurrentLocationButton)
          Positioned(
            bottom: 20,
            right: 20,
            child: FloatingActionButton(
              mini: true,
              heroTag: 'current_location',
              onPressed: _moveToCurrentLocation,
              backgroundColor: AppColors.white,
              foregroundColor: AppColors.primaryTextLight,
              child: const Icon(Icons.my_location),
            ),
          ),
      ],
    );
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    _mapController.dispose();
    super.dispose();
  }
}
