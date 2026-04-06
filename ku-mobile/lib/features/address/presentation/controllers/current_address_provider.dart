import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/core/services/geocoding_service.dart';
import 'package:mobile_app/core/services/location_service.dart';
import 'package:mobile_app/features/address/data/datasources/address_local_datasource.dart';
import 'package:mobile_app/features/address/domain/entities/address.dart';
import 'package:mobile_app/features/address/domain/repositories/address_repository.dart';
import 'package:mobile_app/features/address/domain/usecase/find_nearest_address_usecase.dart';
import 'package:mobile_app/features/address/presentation/controllers/location_controller.dart';

part 'current_address_provider.g.dart';

/// Provider for current address display
/// First tries to get from local datasource, then falls back to location controller
@riverpod
Future<String> currentAddress(CurrentAddressRef ref) async {
  try {
    // First, try to get from local datasource
    final addressLocalDataSource = sl<AddressLocalDataSource>();
    final currentLocationAddress = await addressLocalDataSource
        .getCurrentLocationAddress();

    if (currentLocationAddress != null) {
      // Format address from local datasource
      return _formatCurrentLocationAddress(currentLocationAddress);
    }

    // If not in local datasource, use location controller logic
    final locationState = ref.watch(locationControllerProvider);

    // If location is loading, wait a bit
    if (locationState.isLoading) {
      await Future.delayed(const Duration(milliseconds: 500));
      final updatedState = ref.read(locationControllerProvider);
      return await _getAddressFromLocationState(updatedState);
    }

    return await _getAddressFromLocationState(locationState);
  } catch (e, stackTrace) {
    // Log error for debugging
    debugPrint('Error in currentAddressProvider: $e');
    debugPrint('Stack trace: $stackTrace');
    // Return user-friendly error message
    return 'ไม่สามารถโหลดที่อยู่ได้';
  }
}

Future<String> _getAddressFromLocationState(
  AsyncValue<LocationData> locationState,
) async {
  // Check if location state is in error state
  if (locationState.hasError) {
    debugPrint('Location state has error: ${locationState.error}');
    // Try to get last known location as fallback
    final lastKnown = await sl<LocationService>().getLastKnownLocation();
    if (lastKnown != null) {
      final lat = lastKnown.latitude;
      final lon = lastKnown.longitude;
      return await _getAddressFromLocation(lat, lon);
    }
    return 'ไม่สามารถรับตำแหน่งปัจจุบันได้';
  }

  final locationData = locationState.valueOrNull;

  if (locationData?.currentPosition == null) {
    // Try to get last known location as fallback
    final lastKnown = await sl<LocationService>().getLastKnownLocation();
    if (lastKnown != null) {
      final lat = lastKnown.latitude;
      final lon = lastKnown.longitude;
      return await _getAddressFromLocation(lat, lon);
    }
    return 'ไม่สามารถรับตำแหน่งปัจจุบันได้';
  }

  final position = locationData!.currentPosition!;
  final lat = position.latitude;
  final lon = position.longitude;

  return await _getAddressFromLocation(lat, lon);
}

Future<String> _getAddressFromLocation(double lat, double lon) async {
  try {
    // Find nearest address within 200 meters
    final useCase = FindNearestAddressUseCase(
      sl<LocationService>(),
      sl<AddressRepository>(),
    );
    final result = await useCase(
      latitude: lat,
      longitude: lon,
      radiusInKm: 0.2, // 200 meters
    );

    Address? nearestAddress;

    result.when(
      success: (address) {
        nearestAddress = address;
      },
      error: (failure) {
        debugPrint('Error finding nearest address: ${failure.message}');
        // Will handle geocoding below
      },
    );

    if (nearestAddress != null) {
      // Use nearest address - return address name
      return nearestAddress!.addressName;
    } else {
      // No address found within radius, use geocoding
      final geocodingService = sl<GeocodingService>();
      final geocodingResult = await geocodingService.reverseGeocode(
        latitude: lat,
        longitude: lon,
      );

      if (geocodingResult.hasAddress) {
        return _formatGeocodingResult(geocodingResult);
      } else {
        return 'ไม่สามารถแปลงพิกัดเป็นที่อยู่ได้';
      }
    }
  } catch (e, stackTrace) {
    debugPrint('Error in _getAddressFromLocation: $e');
    debugPrint('Stack trace: $stackTrace');
    return 'ไม่สามารถโหลดที่อยู่ได้';
  }
}

String _formatGeocodingResult(GeocodingResult result) {
  final parts = <String>[];
  if (result.addressLine1 != null && result.addressLine1!.isNotEmpty) {
    parts.add(result.addressLine1!);
  }
  if (result.subDistrict != null && result.subDistrict!.isNotEmpty) {
    parts.add(result.subDistrict!);
  }
  if (result.district != null && result.district!.isNotEmpty) {
    parts.add(result.district!);
  }
  if (result.province != null && result.province!.isNotEmpty) {
    parts.add(result.province!);
  }
  return parts.join(', ');
}

String _formatCurrentLocationAddress(dynamic currentLocationAddress) {
  // Return address name instead of full address
  return currentLocationAddress.addressName;
}
