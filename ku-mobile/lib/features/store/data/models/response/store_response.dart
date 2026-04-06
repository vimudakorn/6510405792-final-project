import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/store/data/models/response/open_time_response.dart';
import 'package:mobile_app/features/store/data/models/response/store_categories_response.dart';
import 'package:mobile_app/features/store/domain/entities/store.dart';
import 'package:mobile_app/core/types/store_type.dart';
import 'package:mobile_app/features/store/domain/types/store_status.dart';

part 'store_response.freezed.dart';

@freezed
class StoreResponse with _$StoreResponse {
  const factory StoreResponse({
    required int storeId,
    required String storeName,
    required StoreType storeType,
    required StoreStatus storeStatus,
    required String storeImagePath,
    required String address,
    required double latitude,
    required double longitude,
    required String phoneNumber,
    required List<OpenTimeResponse> openTimes,
    required List<StoreCategoriesResponse> storeCategories,
    required double rating,
    @Default(0) int reviewCount,
    // Per-star review counts (only for customer-submitted reviews)
    @Default(0) int star1Count,
    @Default(0) int star2Count,
    @Default(0) int star3Count,
    @Default(0) int star4Count,
    @Default(0) int star5Count,
    double? distance,

    /// Delivery price in THB when distance is provided; omit otherwise
    double? deliveryPrice,
    int? behaviorScore,
    bool? isVerify,
  }) = _StoreResponse;

  const StoreResponse._();

  factory StoreResponse.fromJson(Map<String, dynamic> json) {
    return StoreResponse(
      storeId: json['store_id'] as int,
      storeName: json['store_name'] as String,
      storeType:
          StoreType.fromString(json['store_type'] as String?) ?? StoreType.both,
      storeStatus:
          StoreStatus.fromString(json['store_status'] as String?) ??
          StoreStatus.close,
      storeImagePath: json['store_image_path'] as String? ?? '',
      address: json['address'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      phoneNumber: json['phone_number'] as String,
      openTimes:
          (json['open_times'] as List<dynamic>?)
              ?.map(
                (item) =>
                    OpenTimeResponse.fromJson(item as Map<String, dynamic>),
              )
              .toList() ??
          [],
      storeCategories:
          (json['store_category_assignment'] as List<dynamic>?)
              ?.map(
                (item) => StoreCategoriesResponse.fromJson(
                  item as Map<String, dynamic>,
                ),
              )
              .toList() ??
          [],
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (json['review_count'] as num?)?.toInt() ?? 0,
      star1Count: (json['star_1_count'] as num?)?.toInt() ?? 0,
      star2Count: (json['star_2_count'] as num?)?.toInt() ?? 0,
      star3Count: (json['star_3_count'] as num?)?.toInt() ?? 0,
      star4Count: (json['star_4_count'] as num?)?.toInt() ?? 0,
      star5Count: (json['star_5_count'] as num?)?.toInt() ?? 0,
      distance: (json['distance'] as num?)?.toDouble(),
      deliveryPrice: (json['delivery_price'] as num?)?.toDouble(),
      behaviorScore: (json['behavior_score'] as num?)?.toInt(),
      isVerify: json['is_verify'] as bool?,
    );
  }

  Store toEntity() {
    return Store(
      storeId: storeId,
      storeName: storeName,
      storeDescription: null, // not in API response
      storeAddress: address,
      storeImage: storeImagePath.isEmpty ? null : storeImagePath,
      storeLatitude: latitude.toString(),
      storeLongitude: longitude.toString(),
      rating: rating,
      reviewsCount: reviewCount,
      star1Count: star1Count,
      star2Count: star2Count,
      star3Count: star3Count,
      star4Count: star4Count,
      star5Count: star5Count,
      distanceInKm: distance,
      deliveryPriceInThb: deliveryPrice,
      openTimes: openTimes.map((e) => e.toEntity()).toList(),
      storeCategories: storeCategories.map((e) => e.toEntity()).toList(),
      storeType: storeType,
      storeStatus: storeStatus,
      behaviorScore: behaviorScore,
      isVerify: isVerify,
    );
  }
}
