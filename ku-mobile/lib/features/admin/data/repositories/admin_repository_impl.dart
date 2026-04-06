import 'package:mobile_app/core/error/exceptions.dart';
import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/core/models/paged_result.dart';
import 'package:dio/dio.dart';
import 'package:mobile_app/features/admin/data/datasources/admin_datasource.dart';
import 'package:mobile_app/features/admin/domain/entities/admin.dart';
import 'package:mobile_app/features/admin/domain/entities/admin_directory_item.dart';
import 'package:mobile_app/features/admin/domain/entities/behavior_score_deduction_item.dart';
import 'package:mobile_app/features/admin/domain/repositories/admin_repository.dart';
import 'package:mobile_app/features/admin/domain/types/admin_directory_type.dart';

class AdminRepositoryImpl implements AdminRepository {
  final AdminDatasource _dataSource;

  AdminRepositoryImpl({required AdminDatasource dataSource})
    : _dataSource = dataSource;

  @override
  Future<Result<Admin>> getAdminInfo() async {
    try {
      final response = await _dataSource.getAdminInfo();

      if (response.isSuccess && response.data != null) {
        return Result.success(response.data!.toEntity());
      }

      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to load admin info',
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
    } on NotFoundException catch (e) {
      return Result.failure(Failure.notFound(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to load admin info: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<void>> updateAdminInfo({
    required String firstName,
    required String lastName,
  }) async {
    try {
      final response = await _dataSource.updateAdminInfo(
        firstName: firstName,
        lastName: lastName,
      );
      if (response.isSuccess) {
        return const Result.success(null);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to update admin info',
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
    } on NotFoundException catch (e) {
      return Result.failure(Failure.notFound(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to update admin info: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<void>> uploadAdminImage({required String filePath}) async {
    try {
      final multipart = await MultipartFile.fromFile(filePath);
      final response = await _dataSource.uploadAdminImage(file: multipart);
      if (response.isSuccess) {
        return const Result.success(null);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to upload admin image',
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
    } on NotFoundException catch (e) {
      return Result.failure(Failure.notFound(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to upload admin image: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<void>> deleteAdminImage() async {
    try {
      final response = await _dataSource.deleteAdminImage();
      if (response.isSuccess) {
        return const Result.success(null);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to delete admin image',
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
    } on NotFoundException catch (e) {
      return Result.failure(Failure.notFound(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to delete admin image: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<PagedResult<AdminDirectoryItem>>> findAdminDirectoryPagination({
    required AdminDirectoryType type,
    required int offset,
    required int size,
    String? search,
    String? sortBy,
    String? sortType,
  }) async {
    try {
      final response = await _dataSource.findAdminDirectoryPagination(
        type: type,
        offset: offset,
        size: size,
        search: search,
        sortBy: sortBy,
        sortType: sortType,
      );

      if (response.isSuccess) {
        final items =
            response.data
                ?.map((itemResponse) => itemResponse.toEntity())
                .toList() ??
            const <AdminDirectoryItem>[];

        final pageSizeFromResponse = response.pageSize > 0
            ? response.pageSize
            : size;
        // Query `offset` for admin directory is 0-based page index (not row skip).
        final page = response.currentPage > 0
            ? response.currentPage
            : offset + 1;

        // APIs may omit `pagination` or misreport totalPage; treat a full
        // batch as "maybe more" so the client can request the next page.
        final apiSaysMore = response.hasMorePages;
        final gotFullBatch = items.length >= size;
        final hasNextPage = apiSaysMore || gotFullBatch;

        return Result.success(
          PagedResult<AdminDirectoryItem>(
            items: items,
            pageSize: pageSizeFromResponse,
            page: page,
            hasNextPage: hasNextPage,
          ),
        );
      }

      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to load users',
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
    } on NotFoundException catch (e) {
      return Result.failure(Failure.notFound(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to load admin directory: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<void>> verifyStore({required int storeId}) async {
    try {
      final response = await _dataSource.verifyStore(storeId: storeId);
      if (response.isSuccess) {
        return const Result.success(null);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to verify store',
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
    } on NotFoundException catch (e) {
      return Result.failure(Failure.notFound(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(message: 'Failed to verify store: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Result<void>> verifyRider({required int riderId}) async {
    try {
      final response = await _dataSource.verifyRider(riderId: riderId);
      if (response.isSuccess) {
        return const Result.success(null);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to verify rider',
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
    } on NotFoundException catch (e) {
      return Result.failure(Failure.notFound(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(message: 'Failed to verify rider: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Result<PagedResult<BehaviorScoreDeductionItem>>>
  findBehaviorScoreDeductions({
    required String q,
    required int offset,
    required int size,
  }) async {
    try {
      final response = await _dataSource.findBehaviorScoreDeductions(
        q: q,
        offset: offset,
        size: size,
      );

      if (response.isSuccess) {
        final items =
            response.data
                ?.map((row) => row.toEntity())
                .toList() ??
            const <BehaviorScoreDeductionItem>[];

        final pageSizeFromResponse = response.pageSize > 0
            ? response.pageSize
            : size;
        // Query `offset` is 0-based page index (same as admin directory).
        final page = response.currentPage > 0
            ? response.currentPage
            : offset + 1;

        return Result.success(
          PagedResult<BehaviorScoreDeductionItem>(
            items: items,
            pageSize: pageSizeFromResponse,
            page: page,
            hasNextPage: response.hasMorePages,
          ),
        );
      }

      return Result.failure(
        Failure.server(
          message:
              response.errorMessage ?? 'Failed to load behavior deductions',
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
    } on NotFoundException catch (e) {
      return Result.failure(Failure.notFound(message: e.message));
    } catch (e) {
      return Result.failure(
        Failure.unexpected(
          message: 'Failed to load behavior deductions: ${e.toString()}',
        ),
      );
    }
  }
}
