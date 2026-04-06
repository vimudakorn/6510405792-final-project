import 'package:geocoding/geocoding.dart';

/// Result of reverse geocoding
class GeocodingResult {
  final String? addressLine1;
  final String? addressLine2;
  final String? subDistrict;
  final String? district;
  final String? province;
  final String? zipCode;
  final String? country;

  const GeocodingResult({
    this.addressLine1,
    this.addressLine2,
    this.subDistrict,
    this.district,
    this.province,
    this.zipCode,
    this.country,
  });

  bool get hasAddress => addressLine1 != null || subDistrict != null;
}

/// Service for handling geocoding operations
class GeocodingService {
  static final GeocodingService _instance = GeocodingService._internal();
  factory GeocodingService() => _instance;
  GeocodingService._internal();

  /// Reverse geocoding: Convert latitude and longitude to address
  Future<GeocodingResult> reverseGeocode({
    required double latitude,
    required double longitude,
  }) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        latitude,
        longitude,
      );

      if (placemarks.isEmpty) {
        return const GeocodingResult();
      }

      final placemark = placemarks.first;

      // Extract address components
      // In Thailand, the structure is typically:
      // - street: street/soi
      // - subLocality: sub district
      // - locality: district
      // - administrativeArea: province
      // - postalCode: zip code

      String? addressLine1;
      String? addressLine2;

      // Check if street already contains subThoroughfare to avoid duplication
      final street = placemark.street;
      final subThoroughfare = placemark.subThoroughfare;

      if (street != null && street.isNotEmpty) {
        // Check if street already contains subThoroughfare
        final streetContainsSubThoroughfare =
            subThoroughfare != null &&
            subThoroughfare.isNotEmpty &&
            street.contains(subThoroughfare);

        if (streetContainsSubThoroughfare) {
          // Street already contains subThoroughfare, use street as is
          addressLine1 = street;
        } else {
          // Street doesn't contain subThoroughfare, combine them
          if (subThoroughfare != null && subThoroughfare.isNotEmpty) {
            addressLine1 = '$subThoroughfare $street';
          } else {
            addressLine1 = street;
          }
        }
      } else if (placemark.name != null && placemark.name!.isNotEmpty) {
        addressLine1 = placemark.name;
        // If we use name and subThoroughfare exists, put it in addressLine2
        if (subThoroughfare != null && subThoroughfare.isNotEmpty) {
          addressLine2 = subThoroughfare;
        }
      } else if (subThoroughfare != null && subThoroughfare.isNotEmpty) {
        // Fallback: use subThoroughfare as addressLine1 if nothing else available
        addressLine1 = subThoroughfare;
      }

      // Map placemark fields to Thai address structure
      final subDistrict = placemark.subLocality ?? placemark.locality;
      final district = placemark.locality ?? placemark.subAdministrativeArea;
      final province = placemark.administrativeArea;
      final zipCode = placemark.postalCode;
      final country = placemark.country;

      return GeocodingResult(
        addressLine1: addressLine1,
        addressLine2: addressLine2,
        subDistrict: subDistrict,
        district: district,
        province: province,
        zipCode: zipCode,
        country: country,
      );
    } catch (e) {
      // Handle errors (network, no results, etc.)
      return const GeocodingResult();
    }
  }

  /// Forward geocoding: Convert address to latitude and longitude (optional)
  Future<Location?> geocode({required String address}) async {
    try {
      List<Location> locations = await locationFromAddress(address);

      if (locations.isEmpty) {
        return null;
      }

      return locations.first;
    } catch (e) {
      return null;
    }
  }
}
