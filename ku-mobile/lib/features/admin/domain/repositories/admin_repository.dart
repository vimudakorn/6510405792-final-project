import 'package:mobile_app/core/models/paged_result.dart';
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/features/admin/domain/entities/admin_directory_item.dart';
import 'package:mobile_app/features/admin/domain/entities/admin.dart';
import 'package:mobile_app/features/admin/domain/entities/behavior_score_deduction_item.dart';
import 'package:mobile_app/features/admin/domain/types/admin_directory_type.dart';

abstract class AdminRepository {
  Future<Result<Admin>> getAdminInfo();
  Future<Result<void>> updateAdminInfo({
    required String firstName,
    required String lastName,
  });
  Future<Result<void>> uploadAdminImage({required String filePath});
  Future<Result<void>> deleteAdminImage();

  Future<Result<PagedResult<AdminDirectoryItem>>> findAdminDirectoryPagination({
    required AdminDirectoryType type,
    required int offset,
    required int size,
    String? search,
    String? sortBy,
    String? sortType,
  });

  Future<Result<void>> verifyStore({required int storeId});

  Future<Result<void>> verifyRider({required int riderId});

  Future<Result<PagedResult<BehaviorScoreDeductionItem>>>
  findBehaviorScoreDeductions({
    required String q,
    required int offset,
    required int size,
  });
}
