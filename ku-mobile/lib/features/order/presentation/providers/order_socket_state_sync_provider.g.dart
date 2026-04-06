// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_socket_state_sync_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$orderSocketStateSyncHash() =>
    r'379d7a2781cffd1f6a64067998f4a76ea8a127c4';

/// Subscribes once to order socket payloads and patches shared order state
/// ([orderControllerProvider], [newOrdersControllerProvider],
/// [orderDetailControllerProvider]); invalidates [riderActiveOrderProvider]
/// on tracking/status updates.
///
/// Copied from [OrderSocketStateSync].
@ProviderFor(OrderSocketStateSync)
final orderSocketStateSyncProvider =
    NotifierProvider<OrderSocketStateSync, void>.internal(
      OrderSocketStateSync.new,
      name: r'orderSocketStateSyncProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$orderSocketStateSyncHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$OrderSocketStateSync = Notifier<void>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
