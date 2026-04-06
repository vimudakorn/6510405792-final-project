// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rider_finding_socket_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$riderFindingSocketControllerHash() =>
    r'461b822aa8b994c32815b0505c769a383bbc06ac';

/// Controller for rider order-finding page socket lifecycle.
///
/// On build (พร้อมรับงาน): in real mode, refreshes access via
/// [AuthRepository.refreshToken] (same contract as `GET /api/v1/auth/token`),
/// then [SocketClient.updateAuthToken] and waits to reconnect before emitting
/// [rider_ready]. Mock mode skips refresh/reconnect and only emits if already
/// connected. List is filled from [job_offer] events.
///
/// Copied from [RiderFindingSocketController].
@ProviderFor(RiderFindingSocketController)
final riderFindingSocketControllerProvider =
    AutoDisposeNotifierProvider<
      RiderFindingSocketController,
      RiderFindingSocketState
    >.internal(
      RiderFindingSocketController.new,
      name: r'riderFindingSocketControllerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$riderFindingSocketControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$RiderFindingSocketController =
    AutoDisposeNotifier<RiderFindingSocketState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
