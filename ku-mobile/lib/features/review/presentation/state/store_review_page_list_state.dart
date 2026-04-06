import 'package:mobile_app/features/review/domain/entities/store_review_item.dart';

class StoreReviewPageListState {
  const StoreReviewPageListState({
    this.reviews = const [],
    this.pageSize = 5,
    this.currentPage = 0,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.search = '',
    this.sortField = 'created_at',
    this.sortType = 'desc',
  });

  final List<StoreReviewItem> reviews;
  final int pageSize;
  final int currentPage;
  final bool hasMore;
  final bool isLoadingMore;
  final String search;
  final String sortField;
  final String sortType;

  StoreReviewPageListState copyWith({
    List<StoreReviewItem>? reviews,
    int? pageSize,
    int? currentPage,
    bool? hasMore,
    bool? isLoadingMore,
    String? search,
    String? sortField,
    String? sortType,
  }) {
    return StoreReviewPageListState(
      reviews: reviews ?? this.reviews,
      pageSize: pageSize ?? this.pageSize,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      search: search ?? this.search,
      sortField: sortField ?? this.sortField,
      sortType: sortType ?? this.sortType,
    );
  }
}
