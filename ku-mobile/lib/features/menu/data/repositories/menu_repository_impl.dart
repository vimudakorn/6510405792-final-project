import 'package:mobile_app/core/error/exceptions.dart';
import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/features/menu/data/datasources/menu_datasources.dart';
import 'package:mobile_app/features/menu/data/models/request/menu_upsert_request.dart';
import 'package:mobile_app/features/menu/domain/entities/attribute.dart';
import 'package:mobile_app/features/menu/domain/entities/menu.dart';
import 'package:mobile_app/features/menu/domain/repositories/menu_repository.dart';

// Implementation of MenuRepository
class MenuRepositoryImpl implements MenuRepository {
  final MenuDatasource _remoteDataSource;

  MenuRepositoryImpl({required MenuDatasource remoteDataSource})
    : _remoteDataSource = remoteDataSource;

  @override
  Future<Result<List<Menu>>> findMenusList({required int storeId}) async {
    try {
      final response = await _remoteDataSource.findMenusList(storeId: storeId);
      if (response.isSuccess && response.data != null) {
        return Result.success(response.data!.map((e) => e.toEntity()).toList());
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to find menus',
        ),
      );
    } on NetworkException catch (e) {
      return Result.failure(Failure.network(message: e.message));
    } on AuthException catch (e) {
      return Result.failure(Failure.auth(message: e.message));
    } on ServerException catch (e) {
      return Result.failure(
        Failure.server(message: e.message, statusCode: e.statusCode),
      );
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(message: 'Failed to find menus: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Result<List<Menu>>> findOwnMenusList() async {
    try {
      final response = await _remoteDataSource.findOwnMenusList();
      if (response.isSuccess && response.data != null) {
        return Result.success(response.data!.map((e) => e.toEntity()).toList());
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to find own menus',
        ),
      );
    } on NetworkException catch (e) {
      return Result.failure(Failure.network(message: e.message));
    } on AuthException catch (e) {
      return Result.failure(Failure.auth(message: e.message));
    } on ServerException catch (e) {
      return Result.failure(
        Failure.server(message: e.message, statusCode: e.statusCode),
      );
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to find own menus: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<Menu>> findMenuDetail({required int menuId}) async {
    try {
      final response = await _remoteDataSource.findMenuDetail(menuId: menuId);
      if (response.isSuccess && response.data != null) {
        return Result.success(response.data!.toEntity());
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to find menus',
        ),
      );
    } on NetworkException catch (e) {
      return Result.failure(Failure.network(message: e.message));
    } on AuthException catch (e) {
      return Result.failure(Failure.auth(message: e.message));
    } on ServerException catch (e) {
      return Result.failure(
        Failure.server(message: e.message, statusCode: e.statusCode),
      );
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(message: 'Failed to find menus: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Result<List<Menu>>> getMenuRecommendations({
    required double latitude,
    required double longitude,
    int k = 10,
  }) async {
    try {
      final response = await _remoteDataSource.getMenuRecommendations(
        latitude: latitude,
        longitude: longitude,
        k: k,
      );
      if (response.isSuccess && response.data != null) {
        final list = response.data!.map((r) => r.toEntity()).toList();
        return Result.success(list);
      }
      return Result.failure(
        Failure.server(
          message:
              response.errorMessage ?? 'Failed to get menu recommendations',
        ),
      );
    } on NetworkException catch (e) {
      return Result.failure(Failure.network(message: e.message));
    } on AuthException catch (e) {
      return Result.failure(Failure.auth(message: e.message));
    } on ServerException catch (e) {
      return Result.failure(
        Failure.server(message: e.message, statusCode: e.statusCode),
      );
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to get menu recommendations: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<int?>> createMenu({
    required String topic,
    required bool isSale,
    required String name,
    String? description,
    required double price,
    double discount = 0,
    int? stock,
    required List<Attribute> attributes,
  }) async {
    try {
      final request = MenuCreateRequest(
        topic: topic,
        isSale: isSale,
        name: name,
        description: description,
        price: price,
        discount: discount,
        stock: stock,
        attributes: attributes,
      );
      final response = await _remoteDataSource.createMenu(request: request);
      if (response.isSuccess) {
        final menuId = response.data;
        if (menuId == null) {
          return Result.failure(
            Failure.server(
              message:
                  response.header.message ??
                  'สร้างเมนูสำเร็จแต่ไม่ได้รับรหัสเมนูจากเซิร์ฟเวอร์',
            ),
          );
        }
        return Result<int?>.success(menuId);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to create menu',
        ),
      );
    } on NetworkException catch (e) {
      return Result.failure(Failure.network(message: e.message));
    } on AuthException catch (e) {
      return Result.failure(Failure.auth(message: e.message));
    } on ServerException catch (e) {
      return Result.failure(
        Failure.server(message: e.message, statusCode: e.statusCode),
      );
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(message: 'Failed to create menu: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Result<void>> updateMenu({
    required int menuId,
    required String topic,
    required bool isSale,
    required String name,
    String? description,
    required double price,
    double discount = 0,
    int? stock,
    required List<Attribute> attributes,
  }) async {
    try {
      final request = MenuUpdateRequest(
        menuId: menuId,
        topic: topic,
        isSale: isSale,
        name: name,
        description: description,
        price: price,
        discount: discount,
        stock: stock,
        attributes: attributes,
      );
      final response = await _remoteDataSource.updateMenu(request: request);
      if (response.isSuccess) {
        return Result.success(null);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to update menu',
        ),
      );
    } on NetworkException catch (e) {
      return Result.failure(Failure.network(message: e.message));
    } on AuthException catch (e) {
      return Result.failure(Failure.auth(message: e.message));
    } on ServerException catch (e) {
      return Result.failure(
        Failure.server(message: e.message, statusCode: e.statusCode),
      );
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(message: 'Failed to update menu: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Result<void>> deleteMenu({required int menuId}) async {
    try {
      final response = await _remoteDataSource.deleteMenu(menuId: menuId);
      if (response.isSuccess) {
        return Result.success(null);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to delete menu',
        ),
      );
    } on NetworkException catch (e) {
      return Result.failure(Failure.network(message: e.message));
    } on AuthException catch (e) {
      return Result.failure(Failure.auth(message: e.message));
    } on ServerException catch (e) {
      return Result.failure(
        Failure.server(message: e.message, statusCode: e.statusCode),
      );
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(message: 'Failed to delete menu: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Result<void>> uploadMenuImage({
    required int menuId,
    required String filePath,
  }) async {
    try {
      final response = await _remoteDataSource.uploadMenuImage(
        menuId: menuId,
        filePath: filePath,
      );
      if (response.isSuccess) {
        return Result.success(null);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to upload menu image',
        ),
      );
    } on NetworkException catch (e) {
      return Result.failure(Failure.network(message: e.message));
    } on AuthException catch (e) {
      return Result.failure(Failure.auth(message: e.message));
    } on ServerException catch (e) {
      return Result.failure(
        Failure.server(message: e.message, statusCode: e.statusCode),
      );
    } on CacheException catch (e) {
      return Result.failure(Failure.cache(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to upload menu image: ${e.toString()}',
        ),
      );
    }
  }
}
