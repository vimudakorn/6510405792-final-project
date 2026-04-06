// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rider_finding_order_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$riderFindingOrderControllerHash() =>
    r'e76bed86fff319e3a6e68f2c83d23cdf689165ac';

/// Controller for rider order-finding page only. Keeps finding-order state
/// separate from [OrderController] (order history, etc.).
///
/// Copied from [RiderFindingOrderController].
@ProviderFor(RiderFindingOrderController)
final riderFindingOrderControllerProvider =
    AutoDisposeNotifierProvider<
      RiderFindingOrderController,
      AsyncValue<OrderPageListState>
    >.internal(
      RiderFindingOrderController.new,
      name: r'riderFindingOrderControllerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$riderFindingOrderControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$RiderFindingOrderController =
    AutoDisposeNotifier<AsyncValue<OrderPageListState>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
