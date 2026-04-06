class StoreReviewItem {
  const StoreReviewItem({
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
}
