import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile_app/features/favourite/domain/entities/open_time.dart';
import 'package:mobile_app/features/favourite/domain/entities/store_category.dart';

part 'favourite_store.freezed.dart';

@freezed
class FavouriteStore with _$FavouriteStore {
  const factory FavouriteStore({
    required int favouriteStateId,
    required int storeId,
    required String storeName,
    required String storeType,
    required String storeStatus,
    required String storeImagePath,
    required String address,
    required List<OpenTime> openTimes,
    required List<StoreCategory> storeCategories,
    required double latitude,
    required double longitude,
    required String phoneNumber,
    required double rating,
  }) = _FavouriteStore;

  const FavouriteStore._();
}
