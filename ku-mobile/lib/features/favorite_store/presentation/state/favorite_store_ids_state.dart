class FavoriteStoreIdsState {
  const FavoriteStoreIdsState({
    required this.ids,
    required this.pendingStoreIds,
  });

  final Set<int> ids;
  final Set<int> pendingStoreIds;

  static const initial = FavoriteStoreIdsState(
    ids: {},
    pendingStoreIds: {},
  );

  FavoriteStoreIdsState copyWith({
    Set<int>? ids,
    Set<int>? pendingStoreIds,
  }) {
    return FavoriteStoreIdsState(
      ids: ids ?? this.ids,
      pendingStoreIds: pendingStoreIds ?? this.pendingStoreIds,
    );
  }
}
