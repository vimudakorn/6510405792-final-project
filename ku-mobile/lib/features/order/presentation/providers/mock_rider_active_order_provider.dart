import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_app/features/order/domain/entities/order.dart';

/// In mock mode, when rider accepts an order on the finding page,
/// this holds that order (with status e.g. preparing) so [riderActiveOrderProvider]
/// can return it and [RiderLayout] shows [RiderOrderTrackingPage].
final mockRiderActiveOrderProvider = StateProvider<Order?>((ref) => null);
