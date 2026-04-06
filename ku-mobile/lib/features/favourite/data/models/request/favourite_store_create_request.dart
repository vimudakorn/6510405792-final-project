import 'package:freezed_annotation/freezed_annotation.dart';
part 'favourite_store_create_request.freezed.dart';

@freezed
class FavouriteStoreCreateRequest with _$FavouriteStoreCreateRequest {
  const factory FavouriteStoreCreateRequest({
    required int storeId,
  }) = _FavouriteStoreCreateRequest;

  const FavouriteStoreCreateRequest._();

  Map<String, dynamic> toJson() {
    return {
      'store_id': storeId,
    };
  }
}

