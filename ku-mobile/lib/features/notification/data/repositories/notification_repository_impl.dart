import 'package:mobile_app/core/error/exceptions.dart';
import 'package:mobile_app/core/error/failures.dart';
import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/features/notification/data/datasources/notification_datasource.dart';
import 'package:mobile_app/features/notification/domain/entities/notification_list_page_result.dart';
import 'package:mobile_app/features/notification/domain/repositories/notification_repository.dart';
import 'package:mobile_app/features/notification/domain/types/notification_role.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final NotificationDatasource _remoteDataSource;

  NotificationRepositoryImpl({required NotificationDatasource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  @override
  Future<Result<NotificationListPageResult>> getNotificationsPage({
    required NotificationRole role,
    required int pageIndex,
    required int pageSize,
  }) async {
    try {
      final response = await _remoteDataSource.getNotifications(
        role: role.apiValue,
        offset: pageIndex,
        size: pageSize,
      );
      if (response.isSuccess && response.data != null) {
        final entities =
            response.data!.map((item) => item.toEntity()).toList();
        final paging = response.getPagingOrNull();
        final hasMore = paging?.hasNextPage ?? entities.length >= pageSize;
        return Result.success(
          NotificationListPageResult(items: entities, hasMore: hasMore),
        );
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to load notifications',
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
          message: 'Failed to load notifications: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<Result<void>> markAllRead({required NotificationRole role}) async {
    try {
      final response = await _remoteDataSource.markAllRead(role: role.apiValue);
      if (response.isSuccess) {
        return Result.success(null);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to mark all as read',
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
    } catch (e) {
      return Result.failure(
        Failure.unexpected(message: e.toString()),
      );
    }
  }

  @override
  Future<Result<void>> markRead({required int notificationId}) async {
    try {
      final response =
          await _remoteDataSource.markRead(notificationId: notificationId);
      if (response.isSuccess) {
        return Result.success(null);
      }
      return Result.failure(
        Failure.server(
          message: response.errorMessage ?? 'Failed to mark as read',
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
    } catch (e) {
      return Result.failure(
        Failure.unexpected(message: e.toString()),
      );
    }
  }
}
