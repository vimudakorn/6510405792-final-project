import 'package:mobile_app/core/models/response_paging.dart';
import 'package:mobile_app/core/models/response_vo.dart';
import 'package:mobile_app/features/review/data/models/response/store_review_item_response.dart';

abstract class ReviewDatasource {
  /// Submit rider review (stars 1-5, comment = selected tags joined by comma or null)
  Future<ResponseVo<void>> submitRiderReview({
    required String orderId,
    required int stars,
    String? comment,
  });

  /// Submit store review (stars 1-5, comment = selected tags joined by comma or null)
  Future<ResponseVo<void>> submitStoreReview({
    required String orderId,
    required int stars,
    String? comment,
  });

  Future<ResponsePaging<StoreReviewItemResponse>> findStoreReviewsPagination({
    required int storeId,
    required int page,
    required int pageSize,
    required String search,
    required String sortField,
    required String sortType,
  });
}
