import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/core/services/location_service.dart';
import 'package:mobile_app/features/address/domain/entities/address.dart';
import 'package:mobile_app/features/address/domain/repositories/address_repository.dart';

class FindNearestAddressUseCase {
  final LocationService _locationService;
  final AddressRepository _addressRepository;

  FindNearestAddressUseCase(this._locationService, this._addressRepository);

  Future<Result<Address?>> call({
    required double latitude,
    required double longitude,
    double radiusInKm = 1.0, // Default 1km
  }) async {
    try {
      // Get all addresses
      final addressesResult = await _addressRepository.findAddressPagination(
        offset: 0,
        size: 10, // Follow paging default size
        search: null,
        sortBy: null,
        sortType: null,
      );

      return addressesResult.when(
        success: (pagingResult) {
          final addresses = pagingResult.items;
          if (addresses.isEmpty) {
            return Result.success(null);
          }

          // Find nearest address within radius
          final nearestAddress = _locationService.findNearestAddress<Address>(
            currentLat: latitude,
            currentLon: longitude,
            addresses: addresses,
            getLatitude: (address) => address.latitude,
            getLongitude: (address) => address.longitude,
            radiusInMeters: radiusInKm * 1000, // Convert km to meters
          );

          return Result.success(nearestAddress);
        },
        error: (failure) => Result.failure(failure),
      );
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'เกิดข้อผิดพลาดในการค้นหาที่อยู่ใกล้ที่สุด: ${e.toString()}',
        ),
      );
    }
  }
}
