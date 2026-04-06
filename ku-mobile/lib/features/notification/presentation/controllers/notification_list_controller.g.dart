// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_list_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$notificationListControllerHash() =>
    r'1f32cb12b390cc5e8499efa17e805eeec662ee5f';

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

abstract class _$NotificationListController
    extends BuildlessAutoDisposeNotifier<NotificationListUiState> {
  late final NotificationRole role;

  NotificationListUiState build(NotificationRole role);
}

/// See also [NotificationListController].
@ProviderFor(NotificationListController)
const notificationListControllerProvider = NotificationListControllerFamily();

/// See also [NotificationListController].
class NotificationListControllerFamily extends Family<NotificationListUiState> {
  /// See also [NotificationListController].
  const NotificationListControllerFamily();

  /// See also [NotificationListController].
  NotificationListControllerProvider call(NotificationRole role) {
    return NotificationListControllerProvider(role);
  }

  @override
  NotificationListControllerProvider getProviderOverride(
    covariant NotificationListControllerProvider provider,
  ) {
    return call(provider.role);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'notificationListControllerProvider';
}

/// See also [NotificationListController].
class NotificationListControllerProvider
    extends
        AutoDisposeNotifierProviderImpl<
          NotificationListController,
          NotificationListUiState
        > {
  /// See also [NotificationListController].
  NotificationListControllerProvider(NotificationRole role)
    : this._internal(
        () => NotificationListController()..role = role,
        from: notificationListControllerProvider,
        name: r'notificationListControllerProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$notificationListControllerHash,
        dependencies: NotificationListControllerFamily._dependencies,
        allTransitiveDependencies:
            NotificationListControllerFamily._allTransitiveDependencies,
        role: role,
      );

  NotificationListControllerProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.role,
  }) : super.internal();

  final NotificationRole role;

  @override
  NotificationListUiState runNotifierBuild(
    covariant NotificationListController notifier,
  ) {
    return notifier.build(role);
  }

  @override
  Override overrideWith(NotificationListController Function() create) {
    return ProviderOverride(
      origin: this,
      override: NotificationListControllerProvider._internal(
        () => create()..role = role,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        role: role,
      ),
    );
  }

  @override
  AutoDisposeNotifierProviderElement<
    NotificationListController,
    NotificationListUiState
  >
  createElement() {
    return _NotificationListControllerProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is NotificationListControllerProvider && other.role == role;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, role.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin NotificationListControllerRef
    on AutoDisposeNotifierProviderRef<NotificationListUiState> {
  /// The parameter `role` of this provider.
  NotificationRole get role;
}

class _NotificationListControllerProviderElement
    extends
        AutoDisposeNotifierProviderElement<
          NotificationListController,
          NotificationListUiState
        >
    with NotificationListControllerRef {
  _NotificationListControllerProviderElement(super.provider);

  @override
  NotificationRole get role =>
      (origin as NotificationListControllerProvider).role;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
