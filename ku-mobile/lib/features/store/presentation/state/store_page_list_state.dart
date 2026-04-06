import 'package:mobile_app/features/store/domain/entities/store.dart';

/// State for store list with pagination (page size from first response).
class StorePageListState {
  const StorePageListState({
    this.stores = const [],
    this.pageSize = 10,
    this.currentPage = 0,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.search = '',
    this.sortField = 'rating',
    this.sortType = 'desc',
    this.query,
  });

  final List<Store> stores;
  final int pageSize;
  final int currentPage;
  final bool hasMore;
  final bool isLoadingMore;
  final String search;
  final String sortField;
  final String sortType;
  final String? query;

  StorePageListState copyWith({
    List<Store>? stores,
    int? pageSize,
    int? currentPage,
    bool? hasMore,
    bool? isLoadingMore,
    String? search,
    String? sortField,
    String? sortType,
    String? query,
  }) {
    return StorePageListState(
      stores: stores ?? this.stores,
      pageSize: pageSize ?? this.pageSize,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      search: search ?? this.search,
      sortField: sortField ?? this.sortField,
      sortType: sortType ?? this.sortType,
      query: query ?? this.query,
    );
  }
}
