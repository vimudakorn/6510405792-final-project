import 'package:mobile_app/features/order/domain/entities/order.dart';

class OrderPageListState {
  const OrderPageListState({
    this.orders = const [],
    this.pageSize = 10,
    this.currentPage = 0,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.search = '',
    this.sortField = 'created_at',
    this.sortType = 'desc',
    this.includeDetail = false,
    this.type,
  });

  final List<Order> orders;
  final int pageSize;
  final int currentPage;
  final bool hasMore;
  final bool isLoadingMore;
  final String search;
  final String sortField;
  final String sortType;
  final bool includeDetail;
  final String? type;

  OrderPageListState copyWith({
    List<Order>? orders,
    int? pageSize,
    int? currentPage,
    bool? hasMore,
    bool? isLoadingMore,
    String? search,
    String? sortField,
    String? sortType,
    bool? includeDetail,
    String? type,
  }) {
    return OrderPageListState(
      orders: orders ?? this.orders,
      pageSize: pageSize ?? this.pageSize,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      search: search ?? this.search,
      sortField: sortField ?? this.sortField,
      sortType: sortType ?? this.sortType,
      includeDetail: includeDetail ?? this.includeDetail,
      type: type ?? this.type,
    );
  }
}
