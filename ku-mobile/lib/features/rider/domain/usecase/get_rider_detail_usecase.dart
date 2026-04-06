import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/features/rider/domain/entities/rider_detail.dart';
import 'package:mobile_app/features/rider/domain/repositories/rider_repository.dart';

class GetRiderDetailUsecase {
  final RiderRepository repository;

  GetRiderDetailUsecase(this.repository);

  Future<RiderDetail> call() async {
    final result = await repository.getRiderInfo();
    return result.when(
      success: (data) => data,
      error: (failure) => throw Exception(failure.userMessage),
    );
  }
}
