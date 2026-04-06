import 'package:freezed_annotation/freezed_annotation.dart';

part 'store_info.freezed.dart';

@freezed
class StoreInfo with _$StoreInfo {
  const factory StoreInfo({
    required int storeId,
    required String storeName,
    required String phoneNumber,
    required String address,
  }) = _StoreInfo;
}

