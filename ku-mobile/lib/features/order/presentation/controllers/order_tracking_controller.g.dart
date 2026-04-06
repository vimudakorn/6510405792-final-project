// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_tracking_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$orderTrackingControllerHash() =>
    r'caa44ed8a03b2a554a394577d7af02f130fed089';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

abstract class _$OrderTrackingController
    extends BuildlessAutoDisposeNotifier<OrderTrackingState> {
  late final String orderId;

  OrderTrackingState build(String orderId);
}

/// Controller for live order tracking via socket.
///
/// **All order-related socket usage is centralized here:**
/// - [OrderSocketHandler.joinOrderRoom] / [OrderSocketHandler.leaveOrderRoom]
/// - Listeners: [OrderSocketHandler.onJoinedRoom], [OrderSocketHandler.onLeftRoom],
///   [OrderSocketHandler.onOrderTracking], [OrderSocketHandler.onOrderStatusUpdate]
///
/// Pages (e.g. [TrackOrderPage], [RiderOrderTrackingPage], [StoreOrderDetailPage])
/// must only watch [orderTrackingControllerProvider] and must not use
/// [OrderSocketHandler] directly.
///
/// Notification counts and push are handled separately by
/// [NotificationSocketHandler] and [NotificationCountNotifier].
///
/// Copied from [OrderTrackingController].
@ProviderFor(OrderTrackingController)
const orderTrackingControllerProvider = OrderTrackingControllerFamily();

/// Controller for live order tracking via socket.
///
/// **All order-related socket usage is centralized here:**
/// - [OrderSocketHandler.joinOrderRoom] / [OrderSocketHandler.leaveOrderRoom]
/// - Listeners: [OrderSocketHandler.onJoinedRoom], [OrderSocketHandler.onLeftRoom],
///   [OrderSocketHandler.onOrderTracking], [OrderSocketHandler.onOrderStatusUpdate]
///
/// Pages (e.g. [TrackOrderPage], [RiderOrderTrackingPage], [StoreOrderDetailPage])
/// must only watch [orderTrackingControllerProvider] and must not use
/// [OrderSocketHandler] directly.
///
/// Notification counts and push are handled separately by
/// [NotificationSocketHandler] and [NotificationCountNotifier].
///
/// Copied from [OrderTrackingController].
class OrderTrackingControllerFamily extends Family<OrderTrackingState> {
  /// Controller for live order tracking via socket.
  ///
  /// **All order-related socket usage is centralized here:**
  /// - [OrderSocketHandler.joinOrderRoom] / [OrderSocketHandler.leaveOrderRoom]
  /// - Listeners: [OrderSocketHandler.onJoinedRoom], [OrderSocketHandler.onLeftRoom],
  ///   [OrderSocketHandler.onOrderTracking], [OrderSocketHandler.onOrderStatusUpdate]
  ///
  /// Pages (e.g. [TrackOrderPage], [RiderOrderTrackingPage], [StoreOrderDetailPage])
  /// must only watch [orderTrackingControllerProvider] and must not use
  /// [OrderSocketHandler] directly.
  ///
  /// Notification counts and push are handled separately by
  /// [NotificationSocketHandler] and [NotificationCountNotifier].
  ///
  /// Copied from [OrderTrackingController].
  const OrderTrackingControllerFamily();

  /// Controller for live order tracking via socket.
  ///
  /// **All order-related socket usage is centralized here:**
  /// - [OrderSocketHandler.joinOrderRoom] / [OrderSocketHandler.leaveOrderRoom]
  /// - Listeners: [OrderSocketHandler.onJoinedRoom], [OrderSocketHandler.onLeftRoom],
  ///   [OrderSocketHandler.onOrderTracking], [OrderSocketHandler.onOrderStatusUpdate]
  ///
  /// Pages (e.g. [TrackOrderPage], [RiderOrderTrackingPage], [StoreOrderDetailPage])
  /// must only watch [orderTrackingControllerProvider] and must not use
  /// [OrderSocketHandler] directly.
  ///
  /// Notification counts and push are handled separately by
  /// [NotificationSocketHandler] and [NotificationCountNotifier].
  ///
  /// Copied from [OrderTrackingController].
  OrderTrackingControllerProvider call(String orderId) {
    return OrderTrackingControllerProvider(orderId);
  }

  @override
  OrderTrackingControllerProvider getProviderOverride(
    covariant OrderTrackingControllerProvider provider,
  ) {
    return call(provider.orderId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'orderTrackingControllerProvider';
}

/// Controller for live order tracking via socket.
///
/// **All order-related socket usage is centralized here:**
/// - [OrderSocketHandler.joinOrderRoom] / [OrderSocketHandler.leaveOrderRoom]
/// - Listeners: [OrderSocketHandler.onJoinedRoom], [OrderSocketHandler.onLeftRoom],
///   [OrderSocketHandler.onOrderTracking], [OrderSocketHandler.onOrderStatusUpdate]
///
/// Pages (e.g. [TrackOrderPage], [RiderOrderTrackingPage], [StoreOrderDetailPage])
/// must only watch [orderTrackingControllerProvider] and must not use
/// [OrderSocketHandler] directly.
///
/// Notification counts and push are handled separately by
/// [NotificationSocketHandler] and [NotificationCountNotifier].
///
/// Copied from [OrderTrackingController].
class OrderTrackingControllerProvider
    extends
        AutoDisposeNotifierProviderImpl<
          OrderTrackingController,
          OrderTrackingState
        > {
  /// Controller for live order tracking via socket.
  ///
  /// **All order-related socket usage is centralized here:**
  /// - [OrderSocketHandler.joinOrderRoom] / [OrderSocketHandler.leaveOrderRoom]
  /// - Listeners: [OrderSocketHandler.onJoinedRoom], [OrderSocketHandler.onLeftRoom],
  ///   [OrderSocketHandler.onOrderTracking], [OrderSocketHandler.onOrderStatusUpdate]
  ///
  /// Pages (e.g. [TrackOrderPage], [RiderOrderTrackingPage], [StoreOrderDetailPage])
  /// must only watch [orderTrackingControllerProvider] and must not use
  /// [OrderSocketHandler] directly.
  ///
  /// Notification counts and push are handled separately by
  /// [NotificationSocketHandler] and [NotificationCountNotifier].
  ///
  /// Copied from [OrderTrackingController].
  OrderTrackingControllerProvider(String orderId)
    : this._internal(
        () => OrderTrackingController()..orderId = orderId,
        from: orderTrackingControllerProvider,
        name: r'orderTrackingControllerProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$orderTrackingControllerHash,
        dependencies: OrderTrackingControllerFamily._dependencies,
        allTransitiveDependencies:
            OrderTrackingControllerFamily._allTransitiveDependencies,
        orderId: orderId,
      );

  OrderTrackingControllerProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.orderId,
  }) : super.internal();

  final String orderId;

  @override
  OrderTrackingState runNotifierBuild(
    covariant OrderTrackingController notifier,
  ) {
    return notifier.build(orderId);
  }

  @override
  Override overrideWith(OrderTrackingController Function() create) {
    return ProviderOverride(
      origin: this,
      override: OrderTrackingControllerProvider._internal(
        () => create()..orderId = orderId,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        orderId: orderId,
      ),
    );
  }

  @override
  AutoDisposeNotifierProviderElement<
    OrderTrackingController,
    OrderTrackingState
  >
  createElement() {
    return _OrderTrackingControllerProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is OrderTrackingControllerProvider && other.orderId == orderId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, orderId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin OrderTrackingControllerRef
    on AutoDisposeNotifierProviderRef<OrderTrackingState> {
  /// The parameter `orderId` of this provider.
  String get orderId;
}

class _OrderTrackingControllerProviderElement
    extends
        AutoDisposeNotifierProviderElement<
          OrderTrackingController,
          OrderTrackingState
        >
    with OrderTrackingControllerRef {
  _OrderTrackingControllerProviderElement(super.provider);

  @override
  String get orderId => (origin as OrderTrackingControllerProvider).orderId;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
