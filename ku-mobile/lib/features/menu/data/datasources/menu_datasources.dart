import 'package:mobile_app/core/models/response_list.dart';
import 'package:mobile_app/core/models/response_vo.dart';
import 'package:mobile_app/features/menu/data/models/request/menu_upsert_request.dart';
import 'package:mobile_app/features/menu/data/models/response/menu_detail_response.dart';
import 'package:mobile_app/features/menu/data/models/response/total_menu_response.dart';

abstract class MenuDatasource {
  Future<ResponseList<TotalMenuResponse>> findMenusList({required int storeId});
  Future<ResponseList<TotalMenuResponse>> findOwnMenusList();
  Future<ResponseVo<MenuDetailResponse>> findMenuDetail({required int menuId});
  Future<ResponseVo<List<MenuDetailResponse>>> getMenuRecommendations({
    required double latitude,
    required double longitude,
    int k = 10,
  });

  Future<ResponseVo<int>> createMenu({
    required MenuCreateRequest request,
  });

  Future<ResponseVo<void>> updateMenu({
    required MenuUpdateRequest request,
  });

  Future<ResponseVo<void>> deleteMenu({required int menuId});

  Future<ResponseVo<void>> uploadMenuImage({
    required int menuId,
    required String filePath,
  });
}
