import 'package:mobile_app/features/review/domain/entities/store_review_item.dart';

class StoreReviewItemResponse {
  const StoreReviewItemResponse({
    required this.storeReviewId,
    required this.orderId,
    required this.stars,
    this.comment,
    required this.reviewerName,
    required this.createdAt,
  });

  final int storeReviewId;
  final int orderId;
  final int stars;
  final String? comment;
  final String reviewerName;
  final String createdAt;

  factory StoreReviewItemResponse.fromJson(Map<String, dynamic> json) {
    return StoreReviewItemResponse(
      storeReviewId: (json['store_review_id'] as num?)?.toInt() ?? 0,
      orderId: (json['order_id'] as num?)?.toInt() ?? 0,
      stars: (json['stars'] as num?)?.toInt() ?? 0,
      comment: json['comment'] as String?,
      reviewerName: json['reviewer_name'] as String? ?? '',
      createdAt: json['created_at'] as String? ?? '',
    );
  }

  StoreReviewItem toEntity() {
    return StoreReviewItem(
      storeReviewId: storeReviewId,
      orderId: orderId,
      stars: stars,
      comment: comment,
      reviewerName: reviewerName,
      createdAt: createdAt,
    );
  }
}
