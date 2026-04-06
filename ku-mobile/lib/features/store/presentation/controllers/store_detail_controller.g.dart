// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'store_detail_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$storeDetailControllerHash() =>
    r'348099da772dcc50de0ecea6229060916e4dcebb';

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

abstract class _$StoreDetailController
    extends BuildlessAutoDisposeNotifier<AsyncValue<Store?>> {
  late final int storeId;

  AsyncValue<Store?> build(int storeId);
}

/// See also [StoreDetailController].
@ProviderFor(StoreDetailController)
const storeDetailControllerProvider = StoreDetailControllerFamily();

/// See also [StoreDetailController].
class StoreDetailControllerFamily extends Family<AsyncValue<Store?>> {
  /// See also [StoreDetailController].
  const StoreDetailControllerFamily();

  /// See also [StoreDetailController].
  StoreDetailControllerProvider call(int storeId) {
    return StoreDetailControllerProvider(storeId);
  }

  @override
  StoreDetailControllerProvider getProviderOverride(
    covariant StoreDetailControllerProvider provider,
  ) {
    return call(provider.storeId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'storeDetailControllerProvider';
}

/// See also [StoreDetailController].
class StoreDetailControllerProvider
    extends
        AutoDisposeNotifierProviderImpl<
          StoreDetailController,
          AsyncValue<Store?>
        > {
  /// See also [StoreDetailController].
  StoreDetailControllerProvider(int storeId)
    : this._internal(
        () => StoreDetailController()..storeId = storeId,
        from: storeDetailControllerProvider,
        name: r'storeDetailControllerProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$storeDetailControllerHash,
        dependencies: StoreDetailControllerFamily._dependencies,
        allTransitiveDependencies:
            StoreDetailControllerFamily._allTransitiveDependencies,
        storeId: storeId,
      );

  StoreDetailControllerProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.storeId,
  }) : super.internal();

  final int storeId;

  @override
  AsyncValue<Store?> runNotifierBuild(
    covariant StoreDetailController notifier,
  ) {
    return notifier.build(storeId);
  }

  @override
  Override overrideWith(StoreDetailController Function() create) {
    return ProviderOverride(
      origin: this,
      override: StoreDetailControllerProvider._internal(
        () => create()..storeId = storeId,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        storeId: storeId,
      ),
    );
  }

  @override
  AutoDisposeNotifierProviderElement<StoreDetailController, AsyncValue<Store?>>
  createElement() {
    return _StoreDetailControllerProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is StoreDetailControllerProvider && other.storeId == storeId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, storeId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin StoreDetailControllerRef
    on AutoDisposeNotifierProviderRef<AsyncValue<Store?>> {
  /// The parameter `storeId` of this provider.
  int get storeId;
}

class _StoreDetailControllerProviderElement
    extends
        AutoDisposeNotifierProviderElement<
          StoreDetailController,
          AsyncValue<Store?>
        >
    with StoreDetailControllerRef {
  _StoreDetailControllerProviderElement(super.provider);

  @override
  int get storeId => (origin as StoreDetailControllerProvider).storeId;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
