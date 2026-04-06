import 'package:mobile_app/core/error/result.dart';
import 'package:mobile_app/core/models/paged_result.dart';
import 'package:mobile_app/features/review/domain/entities/store_review_item.dart';

abstract class ReviewRepository {
  /// Submit rider review (stars 1-5, comment = selected tags joined by comma or null)
  Future<Result<void>> submitRiderReview({
    required String orderId,
    required int stars,
    String? comment,
  });

  /// Submit store review (stars 1-5, comment = selected tags joined by comma or null)
  Future<Result<void>> submitStoreReview({
    required String orderId,
    required int stars,
    String? comment,
  });

  Future<Result<PagedResult<StoreReviewItem>>> findStoreReviewsPagination({
    required int storeId,
    required int page,
    required int pageSize,
    required String search,
    required String sortField,
    required String sortType,
  });
}
