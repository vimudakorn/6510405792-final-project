/// Generic paging result (shared across domains).
///
/// - `items`: list of items in current page
/// - `pageSize`: page size from server response (preferred source of truth)
/// - `page`: current page (1-based; page 1 => offset 0)
/// - `hasNextPage`: whether more pages are available
class PagedResult<T> {
  const PagedResult({
    required this.items,
    required this.pageSize,
    required this.page,
    required this.hasNextPage,
  });

  final List<T> items;
  final int pageSize;
  final int page;
  final bool hasNextPage;
}

