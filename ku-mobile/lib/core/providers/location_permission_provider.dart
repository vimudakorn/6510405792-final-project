import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../di/service_locator.dart';
import '../services/location_service.dart';

part 'location_permission_provider.g.dart';

/// Location permission state enumeration
enum LocationPermissionState {
  /// Checking permission
  loading,
  /// Waiting for user (denied but can request again)
  waiting,
  /// Permanently denied
  denied,
  /// Granted
  granted,
}

/// Provider for location permission state
/// Returns LocationPermissionState based on current permission status
@riverpod
Future<LocationPermissionState> locationPermissionState(
  LocationPermissionStateRef ref,
) async {
  try {
    final locationService = sl<LocationService>();
    final permission = await locationService.checkPermission();

    if (permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always) {
      return LocationPermissionState.granted;
    } else if (permission == LocationPermission.deniedForever) {
      return LocationPermissionState.denied;
    } else if (permission == LocationPermission.denied) {
      return LocationPermissionState.waiting;
    } else {
      return LocationPermissionState.loading;
    }
  } catch (e) {
    debugPrint('Error checking location permission: $e');
    return LocationPermissionState.denied;
  }
}

/// Legacy provider for backward compatibility
/// Returns true if permission is granted (whileInUse or always), false otherwise
@riverpod
Future<bool> locationPermissionStatus(LocationPermissionStatusRef ref) async {
  final state = await ref.watch(locationPermissionStateProvider.future);
  return state == LocationPermissionState.granted;
}

