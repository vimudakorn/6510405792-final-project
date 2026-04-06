import 'package:mobile_app/features/address/domain/entities/address.dart';

class AddressPageListState {
  const AddressPageListState({
    this.addresses = const [],
    this.pageSize = 10,
    this.currentPage = 0,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.search = '',
    this.sortBy = 'address_id',
    this.sortType = 'desc',
  });

  final List<Address> addresses;
  final int pageSize;
  final int currentPage;
  final bool hasMore;
  final bool isLoadingMore;
  final String search;
  final String sortBy;
  final String sortType;

  AddressPageListState copyWith({
    List<Address>? addresses,
    int? pageSize,
    int? currentPage,
    bool? hasMore,
    bool? isLoadingMore,
    String? search,
    String? sortBy,
    String? sortType,
  }) {
    return AddressPageListState(
      addresses: addresses ?? this.addresses,
      pageSize: pageSize ?? this.pageSize,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      search: search ?? this.search,
      sortBy: sortBy ?? this.sortBy,
      sortType: sortType ?? this.sortType,
    );
  }
}
