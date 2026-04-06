import 'package:mobile_app/core/constants/api_constants.dart';
import 'package:mobile_app/core/models/api_response_factory.dart';
import 'package:mobile_app/core/models/response_paging.dart';
import 'package:mobile_app/core/models/response_vo.dart';
import 'package:mobile_app/core/network/dio_client.dart';
import 'package:mobile_app/features/review/data/datasources/review_datasource.dart';
import 'package:mobile_app/features/review/data/models/response/store_review_item_response.dart';

class ReviewRemoteDatasource implements ReviewDatasource {
  final DioClient _dioClient;

  ReviewRemoteDatasource({required DioClient dioClient}) : _dioClient = dioClient;

  @override
  Future<ResponseVo<void>> submitRiderReview({
    required String orderId,
    required int stars,
    String? comment,
  }) async {
    final body = <String, dynamic>{'stars': stars, 'comment': comment};
    final response = await _dioClient.post(
      ApiConstants.reviewRiderOrder(orderId),
      data: body,
    );
    return ApiResponseFactory.createResponseVo<void>(
      response.data as Map<String, dynamic>,
      (_) {},
    );
  }

  @override
  Future<ResponseVo<void>> submitStoreReview({
    required String orderId,
    required int stars,
    String? comment,
  }) async {
    final body = <String, dynamic>{'stars': stars, 'comment': comment};
    final response = await _dioClient.post(
      ApiConstants.reviewStoreOrder(orderId),
      data: body,
    );
    return ApiResponseFactory.createResponseVo<void>(
      response.data as Map<String, dynamic>,
      (_) {},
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
    final queryParams = <String, dynamic>{
      'offset': page - 1, // Convert page (1-based) to offset (0-based)
      'size': pageSize,
      'q': search,
      'sortField': sortField,
      'sortType': sortType,
    };
    final response = await _dioClient.get(
      ApiConstants.reviewStore(storeId.toString()),
      queryParameters: queryParams,
    );
    return ApiResponseFactory.createResponsePaging<StoreReviewItemResponse>(
      response.data as Map<String, dynamic>,
      (json) => StoreReviewItemResponse.fromJson(json),
    );
  }
}
