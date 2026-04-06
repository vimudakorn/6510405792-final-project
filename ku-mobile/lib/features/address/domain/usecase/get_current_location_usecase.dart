import 'package:geolocator/geolocator.dart';
import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/core/services/location_service.dart';

class GetCurrentLocationUseCase {
  final LocationService _locationService;

  GetCurrentLocationUseCase(this._locationService);

  Future<Result<Position>> call() async {
    try {
      final position = await _locationService.getCurrentLocation();

      if (position == null) {
        return Result.failure(
          Failure.unexpected(
            message: 'ไม่สามารถรับตำแหน่งปัจจุบันได้ กรุณาตรวจสอบการตั้งค่าสถานที่',
          ),
        );
      }

      return Result.success(position);
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'เกิดข้อผิดพลาดในการรับตำแหน่ง: ${e.toString()}',
        ),
      );
    }
  }
}

