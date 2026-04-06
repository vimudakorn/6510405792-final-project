import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// App Lifecycle State Notifier
class AppLifecycleNotifier extends StateNotifier<AppLifecycleState> {
  AppLifecycleNotifier() : super(AppLifecycleState.resumed);

  /// Update app lifecycle state
  void updateState(AppLifecycleState newState) {
    state = newState;
  }
}

/// App Lifecycle Provider
final appLifecycleProvider =
    StateNotifierProvider<AppLifecycleNotifier, AppLifecycleState>(
      (ref) => AppLifecycleNotifier(),
    );

/// App Lifecycle Observer for managing lifecycle changes
class AppLifecycleObserver with WidgetsBindingObserver {
  final WidgetRef ref;

  AppLifecycleObserver(this.ref);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    // Update the provider state
    ref.read(appLifecycleProvider.notifier).updateState(state);

    debugPrint('App lifecycle changed to: $state');
  }
}
