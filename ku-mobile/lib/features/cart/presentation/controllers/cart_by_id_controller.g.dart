// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cart_by_id_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$cartByIdControllerHash() =>
    r'41f998e8e50ac2211ebd3f61e3de3db6fa776167';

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

abstract class _$CartByIdController
    extends BuildlessAutoDisposeNotifier<AsyncValue<Cart?>> {
  late final int cartId;

  AsyncValue<Cart?> build(int cartId);
}

/// See also [CartByIdController].
@ProviderFor(CartByIdController)
const cartByIdControllerProvider = CartByIdControllerFamily();

/// See also [CartByIdController].
class CartByIdControllerFamily extends Family<AsyncValue<Cart?>> {
  /// See also [CartByIdController].
  const CartByIdControllerFamily();

  /// See also [CartByIdController].
  CartByIdControllerProvider call(int cartId) {
    return CartByIdControllerProvider(cartId);
  }

  @override
  CartByIdControllerProvider getProviderOverride(
    covariant CartByIdControllerProvider provider,
  ) {
    return call(provider.cartId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'cartByIdControllerProvider';
}

/// See also [CartByIdController].
class CartByIdControllerProvider
    extends
        AutoDisposeNotifierProviderImpl<CartByIdController, AsyncValue<Cart?>> {
  /// See also [CartByIdController].
  CartByIdControllerProvider(int cartId)
    : this._internal(
        () => CartByIdController()..cartId = cartId,
        from: cartByIdControllerProvider,
        name: r'cartByIdControllerProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$cartByIdControllerHash,
        dependencies: CartByIdControllerFamily._dependencies,
        allTransitiveDependencies:
            CartByIdControllerFamily._allTransitiveDependencies,
        cartId: cartId,
      );

  CartByIdControllerProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.cartId,
  }) : super.internal();

  final int cartId;

  @override
  AsyncValue<Cart?> runNotifierBuild(covariant CartByIdController notifier) {
    return notifier.build(cartId);
  }

  @override
  Override overrideWith(CartByIdController Function() create) {
    return ProviderOverride(
      origin: this,
      override: CartByIdControllerProvider._internal(
        () => create()..cartId = cartId,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        cartId: cartId,
      ),
    );
  }

  @override
  AutoDisposeNotifierProviderElement<CartByIdController, AsyncValue<Cart?>>
  createElement() {
    return _CartByIdControllerProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is CartByIdControllerProvider && other.cartId == cartId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, cartId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin CartByIdControllerRef
    on AutoDisposeNotifierProviderRef<AsyncValue<Cart?>> {
  /// The parameter `cartId` of this provider.
  int get cartId;
}

class _CartByIdControllerProviderElement
    extends
        AutoDisposeNotifierProviderElement<
          CartByIdController,
          AsyncValue<Cart?>
        >
    with CartByIdControllerRef {
  _CartByIdControllerProviderElement(super.provider);

  @override
  int get cartId => (origin as CartByIdControllerProvider).cartId;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
