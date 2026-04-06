// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'current_address_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$currentAddressHash() => r'cb987a997aea00278874f0ae521366e98a4743a2';

/// Provider for current address display
/// First tries to get from local datasource, then falls back to location controller
///
/// Copied from [currentAddress].
@ProviderFor(currentAddress)
final currentAddressProvider = AutoDisposeFutureProvider<String>.internal(
  currentAddress,
  name: r'currentAddressProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$currentAddressHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CurrentAddressRef = AutoDisposeFutureProviderRef<String>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
