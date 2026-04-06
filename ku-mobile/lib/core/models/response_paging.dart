import 'package:freezed_annotation/freezed_annotation.dart';
import 'response_header.dart';
import 'pagination_base.dart';

part 'response_paging.freezed.dart';

@freezed
class ResponsePaging<T> with _$ResponsePaging<T> {
  const factory ResponsePaging({
    required ResponseHeader header,
    List<T>? data,
    PaginationBase? pagination,
  }) = _ResponsePaging<T>;

  const ResponsePaging._();

  /// Check if response is successful
  bool get isSuccess => header.isSuccess;

  /// Check if response has error
  bool get hasError => header.hasError;

  /// Get error message if any
  String? get errorMessage => hasError ? header.message : null;

  /// Throw exception if response has error
  void throwExceptionIfError() {
    if (hasError) {
      throw Exception(header.message ?? 'Unknown error');
    }
  }

  /// Get data or throw exception if response has error
  List<T> getDataOrThrow() {
    throwExceptionIfError();
    return data ?? [];
  }

  /// Get data or return empty list if error or no data
  List<T> getDataOrEmpty() {
    return hasError ? [] : (data ?? []);
  }

  /// Get data count
  int get count => data?.length ?? 0;

  /// Check if data is empty
  bool get isEmpty => count == 0;

  /// Check if data is not empty
  bool get isNotEmpty => count > 0;

  /// Get pagination info or throw exception if response has error
  PaginationBase getPagingOrThrow() {
    throwExceptionIfError();
    if (pagination == null) {
      throw Exception('Pagination data is null');
    }
    return pagination!;
  }

  /// Get pagination info or return null
  PaginationBase? getPagingOrNull() {
    return hasError ? null : pagination;
  }

  /// Check if there are more pages
  bool get hasMorePages => pagination?.hasNextPage ?? false;

  /// Get current page number
  int get currentPage => pagination?.page ?? 1;

  /// Get total pages
  int get totalPages => pagination?.totalPage ?? 1;

  /// Get total rows
  int get totalRows => pagination?.totalRow ?? 0;

  /// Get page size
  int get pageSize => pagination?.pageSize ?? 0;
}
