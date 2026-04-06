import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../di/service_locator.dart' as di;
import '../providers/address_provider.dart';
import '../providers/location_permission_provider.dart';
import '../providers/notification_count_provider.dart';
import '../../features/address/data/datasources/address_local_datasource.dart';
import '../../features/order/presentation/providers/order_socket_state_sync_provider.dart';

/// Clears cached location address, syncs mock or real socket wiring, refreshes
/// permission and address providers. Matches cold boot in MyApp.
///
/// Pass [ProviderContainer] from [Ref.container] in notifiers, or
/// [ProviderScope.containerOf] in widgets — not [WidgetRef] (it is not [Ref]).
Future<void> prepareSessionEnvironment(ProviderContainer container) async {
  try {
    final addressLocalDataSource = di.sl<AddressLocalDataSource>();
    await addressLocalDataSource.clearCurrentLocationAddress();
    debugPrint('Current location address cleared for new session');
  } catch (e) {
    debugPrint('Failed to clear location address for session: $e');
  }

  if (di.toggleMockMode(false)) {
    container.invalidate(orderSocketStateSyncProvider);
    container.invalidate(notificationCountNotifierProvider);
  }

  container.invalidate(locationPermissionStateProvider);
  container.invalidate(currentAddressProvider);
}

/// Runs after auth and profile are ready (cold boot and post-login).
Future<void> completeSessionLocationInit(ProviderContainer container) async {
  debugPrint('Initializing location after session ready...');
  await container
      .read(locationControllerProvider.notifier)
      .initializeLocation();
}
