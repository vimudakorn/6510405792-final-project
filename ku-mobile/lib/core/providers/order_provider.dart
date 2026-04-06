/// Re-exports for Order feature
///
/// This file provides convenient imports for order-related providers
/// that are commonly used across multiple features.
///
/// Usage:
/// ```dart
/// import 'package:mobile_app/core/providers/order_provider.dart';
///
/// // Now you can use:
/// // - orderControllerProvider
/// // - riderActiveOrderProvider
/// ```

// Export order controller (includes generated provider)
export '../../features/order/presentation/controllers/order_controller.dart';
export '../../features/order/presentation/providers/rider_active_order_provider.dart';

