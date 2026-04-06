import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/core/services/geocoding_service.dart';

class ReverseGeocodeUseCase {
  final GeocodingService _geocodingService;

  ReverseGeocodeUseCase(this._geocodingService);

  Future<Result<GeocodingResult>> call({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final result = await _geocodingService.reverseGeocode(
        latitude: latitude,
        longitude: longitude,
      );

      if (!result.hasAddress) {
        return Result.failure(
          Failure.unexpected(
            message: 'ไม่พบข้อมูลที่อยู่สำหรับตำแหน่งนี้',
          ),
        );
      }

      return Result.success(result);
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'เกิดข้อผิดพลาดในการแปลงตำแหน่งเป็นที่อยู่: ${e.toString()}',
        ),
      );
    }
  }
}

