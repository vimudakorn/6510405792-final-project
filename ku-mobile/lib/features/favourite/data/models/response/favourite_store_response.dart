import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/favourite/domain/entities/favourite_store.dart';

part 'favourite_store_response.freezed.dart';

@freezed
class FavouriteStoreResponse with _$FavouriteStoreResponse {
  const factory FavouriteStoreResponse({
    required int favouriteStoreId,
    required int storeId,
    required String storeName,
    required String storeType,
    required String storeStatus,
    required String storeImagePath,
    required String address,
    required double latitude,
    required double longitude,
    required String phoneNumber,
    required double rating,
  }) = _FavouriteStoreResponse;

  const FavouriteStoreResponse._();

  factory FavouriteStoreResponse.fromJson(Map<String, dynamic> json) {
    return FavouriteStoreResponse(
      favouriteStoreId: json['favourite_store_id'] as int,
      storeId: json['store_id'] as int,
      storeName: json['store_name'] as String,
      storeType: json['store_type'] as String,
      storeStatus: json['store_status'] as String,
      storeImagePath: json['store_image_path'] as String,
      address: json['address'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      phoneNumber: json['phone_number'] as String,
      rating: (json['rating'] as num).toDouble(),
    );
  }

  // 👉 แปลงเป็น Entity
  FavouriteStore toEntity() {
    return FavouriteStore(
      favouriteStateId: favouriteStoreId,
      storeId: storeId,
      storeName: storeName,
      storeType: storeType,
      storeStatus: storeStatus,
      storeImagePath: storeImagePath,
      address: address,
      latitude: latitude,
      longitude: longitude,
      phoneNumber: phoneNumber,
      rating: rating, openTimes: [], storeCategories: [],
    );
  }
}