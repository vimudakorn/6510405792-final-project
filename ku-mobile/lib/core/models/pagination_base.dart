import 'package:freezed_annotation/freezed_annotation.dart';

part 'pagination_base.freezed.dart';

@freezed
class PaginationBase with _$PaginationBase {
  const factory PaginationBase({
    required int page,
    required int pageSize,
    required int totalRow,
    int? totalAll,
    required int totalPage,
    String? sortField,
    String? sortType,
  }) = _PaginationBase;

  const PaginationBase._();

  /// Calculate start row number for current page
  int get startRow => ((page - 1) * pageSize) + 1;

  /// Calculate end row number for current page
  int get endRow {
    final end = startRow + pageSize - 1;
    return end > totalRow ? totalRow : end;
  }

  /// Check if there's a next page
  bool get hasNextPage => page < totalPage;

  /// Check if there's a previous page
  bool get hasPreviousPage => page > 1;

  /// Check if this is the first page
  bool get isFirstPage => page == 1;

  /// Check if this is the last page
  bool get isLastPage => page == totalPage;

  /// Get next page number (null if no next page)
  int? get nextPage => hasNextPage ? page + 1 : null;

  /// Get previous page number (null if no previous page)
  int? get previousPage => hasPreviousPage ? page - 1 : null;
}
