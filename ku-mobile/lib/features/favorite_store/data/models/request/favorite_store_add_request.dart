class FavoriteStoreAddRequest {
  const FavoriteStoreAddRequest({required this.storeId});

  final int storeId;

  Map<String, dynamic> toJson() => {'store_id': storeId};
}
