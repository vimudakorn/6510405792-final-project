import 'package:mobile_app/features/admin/domain/entities/admin_directory_item.dart';
import 'package:mobile_app/features/admin/domain/types/admin_directory_type.dart';

class AdminUserPageListState {
  const AdminUserPageListState({
    this.items = const [],
    this.selectedType = AdminDirectoryType.user,
    this.pageSize = 10,
    this.currentPage = 0,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.search = '',
    this.sortBy = 'created_at',
    this.sortType = 'desc',
  });

  final List<AdminDirectoryItem> items;
  final AdminDirectoryType selectedType;
  final int pageSize;
  final int currentPage;
  final bool hasMore;
  final bool isLoadingMore;
  final String search;
  final String sortBy;
  final String sortType;

  AdminUserPageListState copyWith({
    List<AdminDirectoryItem>? items,
    AdminDirectoryType? selectedType,
    int? pageSize,
    int? currentPage,
    bool? hasMore,
    bool? isLoadingMore,
    String? search,
    String? sortBy,
    String? sortType,
  }) {
    return AdminUserPageListState(
      items: items ?? this.items,
      selectedType: selectedType ?? this.selectedType,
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
