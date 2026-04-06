import 'package:flutter/rendering.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mobile_app/core/di/service_locator.dart';
import 'package:mobile_app/core/services/geocoding_service.dart';
import 'package:mobile_app/core/services/location_service.dart';
import 'package:mobile_app/features/address/data/datasources/address_local_datasource.dart';
import 'package:mobile_app/features/address/domain/entities/address.dart';
import 'package:mobile_app/features/address/domain/entities/current_location_address.dart';
import 'package:mobile_app/features/address/domain/repositories/address_repository.dart';
import 'package:mobile_app/features/address/domain/usecase/find_nearest_address_usecase.dart';
import 'package:mobile_app/features/address/domain/usecase/get_current_location_usecase.dart';
import 'package:mobile_app/features/address/domain/usecase/reverse_geocode_usecase.dart';
import 'package:mobile_app/features/profile/data/datasources/profile_local_datasource.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'location_controller.g.dart';

/// Location data model
class LocationData {
  final Position? currentPosition;
  final Address? nearestAddress;
  final GeocodingResult? geocodedAddress;

  const LocationData({
    this.currentPosition,
    this.nearestAddress,
    this.geocodedAddress,
  });

  LocationData copyWith({
    Position? currentPosition,
    Address? nearestAddress,
    GeocodingResult? geocodedAddress,
  }) {
    return LocationData(
      currentPosition: currentPosition ?? this.currentPosition,
      nearestAddress: nearestAddress ?? this.nearestAddress,
      geocodedAddress: geocodedAddress ?? this.geocodedAddress,
    );
  }
}

@riverpod
class LocationController extends _$LocationController {
  @override
  AsyncValue<LocationData> build() {
    return const AsyncValue.data(LocationData());
  }

  /// Get current location
  Future<void> getCurrentLocation() async {
    state = const AsyncValue.loading();

    try {
      final useCase = GetCurrentLocationUseCase(sl<LocationService>());
      final result = await useCase();

      result.when(
        success: (position) {
          final currentData = state.valueOrNull ?? const LocationData();
          state = AsyncValue.data(
            currentData.copyWith(currentPosition: position),
          );
        },
        error: (failure) {
          // Keep existing data if available, just log the error
          final currentData = state.valueOrNull ?? const LocationData();
          debugPrint('Failed to get current location: ${failure.message}');
          state = AsyncValue.data(currentData);
        },
      );
    } catch (error, _) {
      debugPrint('Error getting current location: $error');
      // Keep existing data if available
      final currentData = state.valueOrNull ?? const LocationData();
      state = AsyncValue.data(currentData);
    }
  }

  /// Find nearest address within 1km radius
  Future<void> findNearestAddress({
    required double latitude,
    required double longitude,
    double radiusInKm = 1.0,
  }) async {
    state = const AsyncValue.loading();

    try {
      final useCase = FindNearestAddressUseCase(
        sl<LocationService>(),
        sl<AddressRepository>(),
      );
      final result = await useCase(
        latitude: latitude,
        longitude: longitude,
        radiusInKm: radiusInKm,
      );

      result.when(
        success: (address) {
          final currentData = state.valueOrNull ?? const LocationData();
          state = AsyncValue.data(
            currentData.copyWith(nearestAddress: address),
          );
        },
        error: (failure) {
          // Keep existing data if available
          final currentData = state.valueOrNull ?? const LocationData();
          debugPrint('Failed to find nearest address: ${failure.message}');
          state = AsyncValue.data(currentData);
        },
      );
    } catch (error, _) {
      debugPrint('Error finding nearest address: $error');
      // Keep existing data if available
      final currentData = state.valueOrNull ?? const LocationData();
      state = AsyncValue.data(currentData);
    }
  }

  /// Reverse geocode: Convert lat/long to address
  Future<void> reverseGeocode({
    required double latitude,
    required double longitude,
  }) async {
    state = const AsyncValue.loading();

    try {
      final useCase = ReverseGeocodeUseCase(sl<GeocodingService>());
      final result = await useCase(latitude: latitude, longitude: longitude);

      result.when(
        success: (geocodedResult) {
          final currentData = state.valueOrNull ?? const LocationData();
          state = AsyncValue.data(
            currentData.copyWith(geocodedAddress: geocodedResult),
          );
        },
        error: (failure) {
          // Keep existing data if available
          final currentData = state.valueOrNull ?? const LocationData();
          debugPrint('Failed to reverse geocode: ${failure.message}');
          state = AsyncValue.data(currentData);
        },
      );
    } catch (error, _) {
      debugPrint('Error reverse geocoding: $error');
      // Keep existing data if available
      final currentData = state.valueOrNull ?? const LocationData();
      state = AsyncValue.data(currentData);
    }
  }

  /// Initialize location: Get current location and find nearest address
  Future<void> initializeLocation() async {
    await getCurrentLocation();

    // Check if we successfully got the location
    final currentData = state.valueOrNull;
    if (currentData?.currentPosition != null) {
      await findNearestAddress(
        latitude: currentData!.currentPosition!.latitude,
        longitude: currentData.currentPosition!.longitude,
      );
    } else {
      // Location not available, but don't throw error
      debugPrint('Location not available, skipping nearest address search');
    }
  }

  /// Clear location state
  void clearLocation() {
    state = const AsyncValue.data(LocationData());
  }

  /// Save current location to local datasource
  /// Finds nearest address within 200m, or uses current location with geocoding
  Future<void> saveCurrentLocationToLocal() async {
    try {
      // Get current location
      await getCurrentLocation();
      final currentData = state.valueOrNull;
      
      if (currentData?.currentPosition == null) {
        debugPrint('No current position available');
        return;
      }

      final position = currentData!.currentPosition!;
      final lat = position.latitude;
      final lon = position.longitude;

      // Find nearest address within 200m (0.2km)
      await findNearestAddress(
        latitude: lat,
        longitude: lon,
        radiusInKm: 0.2,
      );

      final updatedData = state.valueOrNull;
      Address? nearestAddress = updatedData?.nearestAddress;

      // Get profile for contact info
      final profileLocalDataSource = sl<ProfileLocalDataSource>();
      final profile = await profileLocalDataSource.getProfile();
      
      final contactName = profile?.fullName ?? 'ผู้ใช้';
      final contactPhoneNumber = profile?.phoneNumber ?? '';

      CurrentLocationAddress currentLocationAddress;

      if (nearestAddress != null) {
        // Use nearest address
        currentLocationAddress = CurrentLocationAddress.fromAddress(nearestAddress);
      } else {
        // No address found within 200m, use current location with geocoding
        await reverseGeocode(latitude: lat, longitude: lon);
        final finalData = state.valueOrNull;
        final geocodedResult = finalData?.geocodedAddress;

        if (geocodedResult == null || !geocodedResult.hasAddress) {
          debugPrint('Failed to geocode current location');
          return;
        }

        // Create full address name from geocoded result (same format as address_map_picker_page)
        final addressNameParts = <String>[];
        if (geocodedResult.addressLine1 != null && geocodedResult.addressLine1!.isNotEmpty) {
          addressNameParts.add(geocodedResult.addressLine1!);
        }
        if (geocodedResult.subDistrict != null && geocodedResult.subDistrict!.isNotEmpty) {
          addressNameParts.add(geocodedResult.subDistrict!);
        }
        if (geocodedResult.district != null && geocodedResult.district!.isNotEmpty) {
          addressNameParts.add(geocodedResult.district!);
        }
        if (geocodedResult.province != null && geocodedResult.province!.isNotEmpty) {
          addressNameParts.add(geocodedResult.province!);
        }
        if (geocodedResult.zipCode != null && geocodedResult.zipCode!.isNotEmpty) {
          addressNameParts.add(geocodedResult.zipCode!);
        }
        final addressName = addressNameParts.isNotEmpty 
            ? addressNameParts.join(', ')
            : 'ตำแหน่งปัจจุบัน';

        currentLocationAddress = CurrentLocationAddress(
          latitude: lat,
          longitude: lon,
          addressName: addressName,
          addressLine1: geocodedResult.addressLine1 ?? '',
          addressLine2: geocodedResult.addressLine2,
          subDistrict: geocodedResult.subDistrict ?? '',
          district: geocodedResult.district ?? '',
          province: geocodedResult.province ?? '',
          zipCode: geocodedResult.zipCode ?? '',
          contactName: contactName,
          contactPhoneNumber: contactPhoneNumber,
        );
      }

      // Save to local datasource
      final addressLocalDataSource = sl<AddressLocalDataSource>();
      await addressLocalDataSource.saveCurrentLocationAddress(currentLocationAddress);
      
      debugPrint('Current location saved to local datasource');
    } catch (error, stackTrace) {
      debugPrint('Error saving current location to local: $error');
      debugPrint('Stack trace: $stackTrace');
    }
  }
}
