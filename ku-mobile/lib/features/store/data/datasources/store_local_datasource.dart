import 'dart:convert';
import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/app_storage.dart';
import '../../domain/entities/open_time.dart';
import '../../domain/entities/store.dart';
import '../../domain/entities/store_category.dart';
import '../../domain/types/store_status.dart';
import 'package:mobile_app/core/types/store_type.dart';

/// Local data source for store (storage operations)
abstract class StoreLocalDataSource {
  /// Get stored store
  Future<Store?> getStore();

  /// Save store to storage
  Future<void> saveStore(Store store);

  /// Clear store data
  Future<void> clearStore();

  /// Check if store exists
  Future<bool> hasStore();
}

/// Implementation of StoreLocalDataSource using AppStorage
class StoreLocalDataSourceImpl implements StoreLocalDataSource {
  final AppStorage _appStorage;
  static const String _storeKey = 'store_data';

  StoreLocalDataSourceImpl(this._appStorage);

  @override
  Future<Store?> getStore() async {
    try {
      final storeJson = await _appStorage.getString(_storeKey);

      // No store stored
      if (storeJson == null || storeJson.isEmpty) {
        return null;
      }

      // Parse JSON to Store
      final Map<String, dynamic> json = jsonDecode(storeJson);
      return _fromJson(json);
    } catch (e) {
      throw CacheException(
        message: 'Failed to get store from storage',
        originalError: e,
      );
    }
  }

  @override
  Future<void> saveStore(Store store) async {
    try {
      // Convert Store to JSON
      final json = _toJson(store);
      final storeJson = jsonEncode(json);

      await _appStorage.saveString(_storeKey, storeJson);
    } catch (e) {
      throw CacheException(
        message: 'Failed to save store to storage',
        originalError: e,
      );
    }
  }

  @override
  Future<void> clearStore() async {
    try {
      await _appStorage.remove(_storeKey);
    } catch (e) {
      throw CacheException(
        message: 'Failed to clear store from storage',
        originalError: e,
      );
    }
  }

  @override
  Future<bool> hasStore() async {
    try {
      final store = await _appStorage.getString(_storeKey);
      return store != null && store.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Convert Store to JSON
  Map<String, dynamic> _toJson(Store store) {
    return {
      'storeId': store.storeId,
      'storeName': store.storeName,
      'storeDescription': store.storeDescription,
      'storeAddress': store.storeAddress,
      'storeImage': store.storeImage,
      'storeLatitude': store.storeLatitude,
      'storeLongitude': store.storeLongitude,
      'rating': store.rating,
      'reviewsCount': store.reviewsCount,
      'distanceInKm': store.distanceInKm,
      'deliveryPriceInThb': store.deliveryPriceInThb,
      'openTimes': store.openTimes
          .map(
            (e) => {
              'dayOfWeek': e.dayOfWeek,
              'openTime': e.openTime,
              'closeTime': e.closeTime,
            },
          )
          .toList(),
      'storeCategories': store.storeCategories
          .map(
            (e) => {
              'storeCategoryId': e.storeCategoryId,
              'storeCategoryName': e.storeCategoryName,
              'storeCategoryDescription': e.storeCategoryDescription,
            },
          )
          .toList(),
      'storeType': store.storeType.value,
      'storeStatus': store.storeStatus.value,
      'behaviorScore': store.behaviorScore,
      'isVerify': store.isVerify,
    };
  }

  /// Convert JSON to Store
  Store _fromJson(Map<String, dynamic> json) {
    return Store(
      storeId: json['storeId'] as int,
      storeName: json['storeName'] as String,
      storeDescription: json['storeDescription'] as String?,
      storeAddress: json['storeAddress'] as String,
      storeImage: json['storeImage'] as String?,
      storeLatitude: json['storeLatitude'] as String,
      storeLongitude: json['storeLongitude'] as String,
      rating: (json['rating'] as num).toDouble(),
      reviewsCount: json['reviewsCount'] as int,
      distanceInKm: (json['distanceInKm'] as num?)?.toDouble(),
      deliveryPriceInThb: (json['deliveryPriceInThb'] as num?)?.toDouble(),
      openTimes: (json['openTimes'] as List<dynamic>)
          .map(
            (e) => OpenTime(
              dayOfWeek: e['dayOfWeek'] as int,
              openTime: e['openTime'] as String?,
              closeTime: e['closeTime'] as String?,
            ),
          )
          .toList(),
      storeCategories: (json['storeCategories'] as List<dynamic>)
          .map(
            (e) => StoreCategory(
              storeCategoryId: e['storeCategoryId'] as int,
              storeCategoryName: e['storeCategoryName'] as String,
              storeCategoryDescription:
                  e['storeCategoryDescription'] as String?,
            ),
          )
          .toList(),
      storeType:
          StoreType.fromString(json['storeType'] as String?) ?? StoreType.both,
      storeStatus:
          StoreStatus.fromString(json['storeStatus'] as String?) ??
          StoreStatus.close,
      behaviorScore: (json['behaviorScore'] as num?)?.toInt(),
      isVerify: json['isVerify'] as bool?,
    );
  }
}
