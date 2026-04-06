// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_count_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$notificationCountNotifierHash() =>
    r'1d8db3b211e21a1e6e043752b227c808418c21a3';

/// Notification count provider
/// Manages notification counts from Socket.IO events
///
/// Copied from [NotificationCountNotifier].
@ProviderFor(NotificationCountNotifier)
final notificationCountNotifierProvider =
    NotifierProvider<NotificationCountNotifier, int>.internal(
      NotificationCountNotifier.new,
      name: r'notificationCountNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$notificationCountNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$NotificationCountNotifier = Notifier<int>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
