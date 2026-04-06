// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'new_orders_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$newOrdersControllerHash() =>
    r'dabe3dc0cef252e6a741f9e32ce521ea565ae798';

/// Provider for new orders (pending orders for specific store)
///
/// Copied from [NewOrdersController].
@ProviderFor(NewOrdersController)
final newOrdersControllerProvider =
    NotifierProvider<NewOrdersController, AsyncValue<List<Order>>>.internal(
      NewOrdersController.new,
      name: r'newOrdersControllerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$newOrdersControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$NewOrdersController = Notifier<AsyncValue<List<Order>>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
