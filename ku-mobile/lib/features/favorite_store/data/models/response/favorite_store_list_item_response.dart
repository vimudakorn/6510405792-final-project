class FavoriteStoreListItemResponse {
  const FavoriteStoreListItemResponse({
    required this.storeId,
    required this.storeName,
  });

  final int storeId;
  final String storeName;

  factory FavoriteStoreListItemResponse.fromJson(Map<String, dynamic> json) {
    return FavoriteStoreListItemResponse(
      storeId: json['store_id'] as int,
      storeName: json['store_name'] as String,
    );
  }
}
