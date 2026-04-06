import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

/// Service for handling location-related operations
class LocationService {
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();

  Position? _lastKnownPosition;
  Position? get lastKnownPosition => _lastKnownPosition;

  /// Check if location services are enabled
  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  /// Check location permission status
  Future<LocationPermission> checkPermission() async {
    return await Geolocator.checkPermission();
  }

  /// Request location permission
  Future<LocationPermission> requestPermission() async {
    // First check if location services are enabled
    bool serviceEnabled = await isLocationServiceEnabled();
    if (!serviceEnabled) {
      debugPrint('LocationService: Location services are disabled');
      // Location services are disabled, return denied
      return LocationPermission.denied;
    }

    // Check current permission status
    LocationPermission permission = await checkPermission();
    debugPrint('LocationService: Current permission status: $permission');

    // Request permission if denied or whileInUse
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.whileInUse) {
      // Request permission
      debugPrint('LocationService: Requesting location permission...');
      permission = await Geolocator.requestPermission();
      debugPrint('LocationService: Permission request result: $permission');
    }

    return permission;
  }

  /// Get current location
  Future<Position?> getCurrentLocation() async {
    try {
      debugPrint('LocationService: Getting current location...');

      // Check and request permission
      LocationPermission permission = await requestPermission();

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        debugPrint(
          'LocationService: Permission denied, trying last known location...',
        );
        // Try to get last known location as fallback
        final lastKnown = await getLastKnownLocation();
        if (lastKnown != null) {
          debugPrint(
            'LocationService: Using last known location: ${lastKnown.latitude}, ${lastKnown.longitude}',
          );
        } else {
          debugPrint('LocationService: No last known location available');
        }
        return lastKnown;
      }

      debugPrint(
        'LocationService: Permission granted, getting current position...',
      );
      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      _lastKnownPosition = position;
      debugPrint(
        'LocationService: Got current position: ${position.latitude}, ${position.longitude}',
      );
      return position;
    } catch (e) {
      debugPrint('LocationService: Error getting current location: $e');
      // Handle errors (timeout, permission denied, etc.)
      // Try to get last known location as fallback
      final lastKnown = await getLastKnownLocation();
      if (lastKnown != null) {
        debugPrint(
          'LocationService: Using last known location as fallback: ${lastKnown.latitude}, ${lastKnown.longitude}',
        );
      }
      return lastKnown;
    }
  }

  /// Get last known location (cached)
  Future<Position?> getLastKnownLocation() async {
    try {
      LocationPermission permission = await checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      Position? position = await Geolocator.getLastKnownPosition();
      if (position != null) {
        _lastKnownPosition = position;
      }
      return position ?? _lastKnownPosition;
    } catch (e) {
      return _lastKnownPosition;
    }
  }

  /// Calculate distance between two coordinates using Haversine formula
  /// Returns distance in meters
  double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
  }

  /// Calculate distance in kilometers
  double calculateDistanceInKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    return calculateDistance(lat1, lon1, lat2, lon2) / 1000;
  }

  /// Find nearest address within specified radius (in meters)
  /// Returns the nearest address if found, null otherwise
  T? findNearestAddress<T>({
    required double currentLat,
    required double currentLon,
    required List<T> addresses,
    required double Function(T) getLatitude,
    required double Function(T) getLongitude,
    double radiusInMeters = 1000, // Default 1km
  }) {
    if (addresses.isEmpty) return null;

    T? nearestAddress;
    double minDistance = double.infinity;

    for (final address in addresses) {
      final addressLat = getLatitude(address);
      final addressLon = getLongitude(address);

      final distance = calculateDistance(
        currentLat,
        currentLon,
        addressLat,
        addressLon,
      );

      if (distance <= radiusInMeters && distance < minDistance) {
        minDistance = distance;
        nearestAddress = address;
      }
    }

    return nearestAddress;
  }

  /// Check if a location is within radius of another location
  bool isWithinRadius({
    required double lat1,
    required double lon1,
    required double lat2,
    required double lon2,
    required double radiusInMeters,
  }) {
    final distance = calculateDistance(lat1, lon1, lat2, lon2);
    return distance <= radiusInMeters;
  }
}
