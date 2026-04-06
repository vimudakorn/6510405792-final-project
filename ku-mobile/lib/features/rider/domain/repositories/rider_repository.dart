import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/features/rider/domain/entities/rider_detail.dart';

abstract class RiderRepository {
  Future<Result<RiderDetail>> getRiderInfo();
  Future<Result<void>> uploadRiderImage({required String filePath});
  Future<Result<void>> deleteRiderImage();

  Future<Result<void>> registerRider({
    required String studentCardFrontPath,
    required String studentCardBackPath,
    required String firstName,
    required String lastName,
    required String studentId,
    required String faculty,
    required String department,
  });
}
