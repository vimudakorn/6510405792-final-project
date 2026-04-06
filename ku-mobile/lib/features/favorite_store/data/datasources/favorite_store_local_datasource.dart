import 'dart:convert';

import 'package:mobile_app/core/constants/storage_keys.dart';
import 'package:mobile_app/core/error/exceptions.dart';
import 'package:mobile_app/core/storage/app_storage.dart';

abstract class FavoriteStoreLocalDataSource {
  Future<List<int>> getFavoriteStoreIds();

  Future<void> saveFavoriteStoreIds(List<int> ids);
}

class FavoriteStoreLocalDataSourceImpl implements FavoriteStoreLocalDataSource {
  FavoriteStoreLocalDataSourceImpl(this._appStorage);

  final AppStorage _appStorage;

  @override
  Future<List<int>> getFavoriteStoreIds() async {
    try {
      final raw = await _appStorage.getString(StorageKeys.favoriteStoreIds);
      if (raw == null || raw.isEmpty) return [];
      final decoded = jsonDecode(raw);
      if (decoded is! List<dynamic>) return [];
      return decoded.map((e) => (e as num).toInt()).toList();
    } catch (e) {
      throw CacheException(
        message: 'Failed to read favorite store ids',
        originalError: e,
      );
    }
  }

  @override
  Future<void> saveFavoriteStoreIds(List<int> ids) async {
    try {
      final unique = ids.toSet().toList()..sort();
      await _appStorage.saveString(
        StorageKeys.favoriteStoreIds,
        jsonEncode(unique),
      );
    } catch (e) {
      throw CacheException(
        message: 'Failed to save favorite store ids',
        originalError: e,
      );
    }
  }
}
