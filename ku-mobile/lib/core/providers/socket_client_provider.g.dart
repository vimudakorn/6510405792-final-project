// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'socket_client_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$socketConnectionManagerHash() =>
    r'41a5499cc45bf99fa798437e732d314059209edc';

/// Socket connection manager
/// Automatically connects/disconnects Socket.IO based on auth state
///
/// Copied from [SocketConnectionManager].
@ProviderFor(SocketConnectionManager)
final socketConnectionManagerProvider =
    AutoDisposeNotifierProvider<SocketConnectionManager, void>.internal(
      SocketConnectionManager.new,
      name: r'socketConnectionManagerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$socketConnectionManagerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$SocketConnectionManager = AutoDisposeNotifier<void>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
