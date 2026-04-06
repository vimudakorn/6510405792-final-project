import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/features/menu/domain/entities/attribute.dart';
import 'package:mobile_app/features/menu/domain/entities/menu.dart';

abstract class MenuRepository {
  Future<Result<List<Menu>>> findMenusList({required int storeId});
  Future<Result<List<Menu>>> findOwnMenusList();

  Future<Result<Menu>> findMenuDetail({required int menuId});

  Future<Result<List<Menu>>> getMenuRecommendations({
    required double latitude,
    required double longitude,
    int k = 10,
  });

  Future<Result<int?>> createMenu({
    required String topic,
    required bool isSale,
    required String name,
    String? description,
    required double price,
    double discount = 0,
    int? stock,
    required List<Attribute> attributes,
  });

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
  });

  Future<Result<void>> deleteMenu({required int menuId});

  Future<Result<void>> uploadMenuImage({
    required int menuId,
    required String filePath,
  });

  // Future<Result<void>> createOwnMenu({
  //   required String name,
  //   String? description,
  //   required String phoneNumber,
  //   required String address,
  //   required double latitude,
  //   required double longitude,
  //   required StoreType storeType,
  //   List<int>? storeCategories,
  //   List<OpenTime>? openTimes,
  // });
}
