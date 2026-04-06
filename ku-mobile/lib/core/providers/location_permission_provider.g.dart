// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'location_permission_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$locationPermissionStateHash() =>
    r'81d4509cadd5885785596e88442e577aa926943a';

/// Provider for location permission state
/// Returns LocationPermissionState based on current permission status
///
/// Copied from [locationPermissionState].
@ProviderFor(locationPermissionState)
final locationPermissionStateProvider =
    AutoDisposeFutureProvider<LocationPermissionState>.internal(
      locationPermissionState,
      name: r'locationPermissionStateProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$locationPermissionStateHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef LocationPermissionStateRef =
    AutoDisposeFutureProviderRef<LocationPermissionState>;
String _$locationPermissionStatusHash() =>
    r'845a144e17c537711ebe156c8b66c416c756ec07';

/// Legacy provider for backward compatibility
/// Returns true if permission is granted (whileInUse or always), false otherwise
///
/// Copied from [locationPermissionStatus].
@ProviderFor(locationPermissionStatus)
final locationPermissionStatusProvider =
    AutoDisposeFutureProvider<bool>.internal(
      locationPermissionStatus,
      name: r'locationPermissionStatusProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$locationPermissionStatusHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef LocationPermissionStatusRef = AutoDisposeFutureProviderRef<bool>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
