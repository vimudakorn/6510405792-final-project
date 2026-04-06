import 'package:mobile_app/features/order/domain/types/order_status.dart';

/// Parses [search] as used by order history pagination (`status=...`,
/// optionally `rider_id=...,status=a|status=b`).
///
/// Returns `null` when no `status=` clause exists (e.g. `store_id=26` or
/// `rider_id=5` only) so socket patches keep the full list for client-side
/// filters.
Set<OrderStatus>? allowedStatusesFromPaginationSearch(String search) {
  if (search.trim().isEmpty) return null;

  final found = <OrderStatus>{};
  for (final segment in search
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)) {
    for (final arm in segment
        .split('|')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)) {
      if (arm.startsWith('status=')) {
        final raw = arm.substring('status='.length).trim();
        final st = OrderStatus.fromString(raw);
        if (st != null) found.add(st);
      }
    }
  }

  if (found.isEmpty) return null;
  return found;
}
