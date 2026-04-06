import 'package:mobile_app/core/models/response_header.dart';
import 'package:mobile_app/core/models/response_paging.dart';
import 'package:mobile_app/core/models/response_vo.dart';
import 'package:mobile_app/features/review/data/models/response/store_review_item_response.dart';
import 'package:mobile_app/features/review/data/datasources/review_datasource.dart';

class ReviewMockDatasource implements ReviewDatasource {
  final Duration _delay = const Duration(milliseconds: 1200);

  @override
  Future<ResponseVo<void>> submitRiderReview({
    required String orderId,
    required int stars,
    String? comment,
  }) async {
    await Future.delayed(_delay);
    return ResponseVo<void>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Rider review submitted successfully',
        timestamp: DateTime.now(),
      ),
      data: null,
    );
  }

  @override
  Future<ResponseVo<void>> submitStoreReview({
    required String orderId,
    required int stars,
    String? comment,
  }) async {
    await Future.delayed(_delay);
    return ResponseVo<void>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Store review submitted successfully',
        timestamp: DateTime.now(),
      ),
      data: null,
    );
  }

  @override
  Future<ResponsePaging<StoreReviewItemResponse>> findStoreReviewsPagination({
    required int storeId,
    required int page,
    required int pageSize,
    required String search,
    required String sortField,
    required String sortType,
  }) async {
    await Future.delayed(_delay);
    return ResponsePaging<StoreReviewItemResponse>(
      header: ResponseHeader(
        statusCode: 200,
        message: 'Store reviews retrieved successfully',
        timestamp: DateTime.now(),
      ),
      data: const [],
      pagination: null,
    );
  }
}
