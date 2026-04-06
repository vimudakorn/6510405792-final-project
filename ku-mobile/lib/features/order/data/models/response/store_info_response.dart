import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/order/domain/entities/store_info.dart';

part 'store_info_response.freezed.dart';

@freezed
class StoreInfoResponse with _$StoreInfoResponse {
  const factory StoreInfoResponse({
    required int storeId,
    required String storeName,
    required String phoneNumber,
    required String address,
  }) = _StoreInfoResponse;

  const StoreInfoResponse._();

  factory StoreInfoResponse.fromJson(Map<String, dynamic> json) {
    final storeIdRaw = json['store_id'];
    final storeId = storeIdRaw is int
        ? storeIdRaw
        : storeIdRaw is num
        ? storeIdRaw.toInt()
        : int.parse(storeIdRaw.toString());
    return StoreInfoResponse(
      storeId: storeId,
      storeName: json['store_name'] as String,
      phoneNumber: json['phone_number'] as String,
      address: json['address'] as String,
    );
  }

  StoreInfo toEntity() {
    return StoreInfo(
      storeId: storeId,
      storeName: storeName,
      phoneNumber: phoneNumber,
      address: address,
    );
  }
}
