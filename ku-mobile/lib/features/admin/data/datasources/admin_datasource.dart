import 'package:mobile_app/core/models/response_vo.dart';
import 'package:mobile_app/core/models/response_paging.dart';
import 'package:dio/dio.dart';
import 'package:mobile_app/features/admin/data/models/response/admin_directory_item_response.dart';
import 'package:mobile_app/features/admin/data/models/response/admin_info_response.dart';
import 'package:mobile_app/features/admin/data/models/response/behavior_score_deduction_response.dart';
import 'package:mobile_app/features/admin/domain/types/admin_directory_type.dart';

abstract class AdminDatasource {
  Future<ResponseVo<AdminInfoResponse>> getAdminInfo();
  Future<ResponseVo<void>> updateAdminInfo({
    required String firstName,
    required String lastName,
  });
  Future<ResponseVo<void>> uploadAdminImage({required MultipartFile file});
  Future<ResponseVo<void>> deleteAdminImage();

  Future<ResponsePaging<AdminDirectoryItemResponse>>
  findAdminDirectoryPagination({
    required AdminDirectoryType type,
    required int offset,
    required int size,
    String? search,
    String? sortBy,
    String? sortType,
  });

  Future<ResponseVo<void>> verifyStore({required int storeId});

  Future<ResponseVo<void>> verifyRider({required int riderId});

  Future<ResponsePaging<BehaviorScoreDeductionResponse>>
  findBehaviorScoreDeductions({
    required String q,
    required int offset,
    required int size,
  });
}
