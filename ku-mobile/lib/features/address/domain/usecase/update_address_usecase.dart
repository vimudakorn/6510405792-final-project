import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/features/address/domain/repositories/address_repository.dart';
import 'package:mobile_app/features/address/domain/types/address_label_type.dart';

class UpdateAddressUseCase {
  final AddressRepository repository;

  UpdateAddressUseCase(this.repository);

  Future<Result<void>> call({
    required int addressId,
    required String contactName,
    required String contactPhoneNumber,
    required String addressName,
    required String addressLine1,
    String? addressLine2,
    required String subDistrict,
    required String district,
    required String province,
    required String zipCode,
    required double latitude,
    required double longitude,
    AddressLabelType? label,
    String? note,
  }) async {
    try {
      final result = await repository.updateAddress(
        addressId: addressId,
        contactName: contactName,
        contactPhoneNumber: contactPhoneNumber,
        addressName: addressName,
        addressLine1: addressLine1,
        addressLine2: addressLine2,
        subDistrict: subDistrict,
        district: district,
        province: province,
        zipCode: zipCode,
        latitude: latitude,
        longitude: longitude,
        label: label,
        note: note,
      );
      return result.when(
        success: (data) => Result.success(data),
        error: (failure) => Result.failure(failure),
      );
    } on ValidationFailure catch (failure) {
      return Result.failure(failure);
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to update address: ${e.toString()}',
        ),
      );
    }
  }
}
