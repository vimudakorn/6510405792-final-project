import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:responsive_framework/responsive_framework.dart';

import 'core/config/app_config.dart';
import 'core/di/service_locator.dart' as di;
import 'core/storage/app_storage.dart';
import 'core/types/user_template_type.dart';
import 'core/providers/address_provider.dart';
import 'core/providers/auth_provider.dart'; // Includes AuthState
import 'core/providers/location_permission_provider.dart'
    show LocationPermissionState, locationPermissionStateProvider;
import 'core/providers/router_provider.dart';
import 'core/providers/socket_client_provider.dart';
import 'features/order/presentation/providers/order_socket_state_sync_provider.dart';
import 'core/services/app_initialization_service.dart';
import 'core/services/session_environment_bootstrap.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/responsive.dart';
import 'core/utils/system_ui_helper.dart';
import 'core/widget/splash_screen_widget.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize app services
  await AppInitializationService().initialize();

  // Initialize service locator
  debugPrint('Initializing service locator...');
  await di.init();
  debugPrint('Service locator initialized');

  await AppStorage().saveCurrentTemplateType(UserTemplateType.user);

  runApp(const ProviderScope(child: MyApp()));
  debugPrint('App started with ProviderScope');
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> with WidgetsBindingObserver {
  bool _isAppReady = false;
  static const Duration _minSplashDuration = Duration(milliseconds: 1200);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Initialize app after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeApp();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      // Re-check permission after user responds to system dialog / settings.
      ref.invalidate(locationPermissionStateProvider);
    }
  }

  /// Initialize app after first frame
  Future<void> _initializeApp() async {
    final splashStart = DateTime.now();
    final authState = ref.read(authControllerProvider);

    // Check if initial state
    final isInitial = authState.maybeWhen(
      initial: () => true,
      orElse: () => false,
    );

    if (isInitial) {
      final ProviderContainer sessionRoot = ProviderScope.containerOf(
        context,
        listen: false,
      );
      await prepareSessionEnvironment(sessionRoot);

      await ref.read(authControllerProvider.notifier).checkAuthStatus();

      if (!mounted) return;
      await completeSessionLocationInit(sessionRoot);
    }

    final elapsed = DateTime.now().difference(splashStart);
    final remaining = _minSplashDuration - elapsed;
    if (remaining > Duration.zero) {
      await Future.delayed(remaining);
    }

    if (!mounted) return;
    setState(() {
      _isAppReady = true;
    });
  }

  /// Save current location to local storage when permission is granted
  Future<void> _saveCurrentLocationWhenGranted() async {
    try {
      debugPrint(
        'Permission granted, saving current location to local storage...',
      );
      await ref
          .read(locationControllerProvider.notifier)
          .saveCurrentLocationToLocal();

      // Invalidate currentAddressProvider to refresh the address display
      ref.invalidate(currentAddressProvider);
      debugPrint('Current location saved and address provider invalidated');
    } catch (e) {
      debugPrint('Failed to save current location when granted: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('Building MyApp widget');

    // Watch auth state for logging
    final authState = ref.watch(authControllerProvider);
    debugPrint('Current auth state: ${authState.toString()}');
    debugPrint(
      'System language: ${WidgetsBinding.instance.platformDispatcher.locale.languageCode}',
    );

    // Initialize Socket.IO connection manager
    // This will automatically connect/disconnect based on auth state
    ref.watch(socketConnectionManagerProvider);

    // Patch order list/detail state from socket (order_tracking / order_status_update)
    ref.watch(orderSocketStateSyncProvider);

    // Listen to location permission state changes
    // When permission is granted, save current location to local storage
    ref.listen<AsyncValue<LocationPermissionState>>(
      locationPermissionStateProvider,
      (previous, next) {
        final previousState = previous?.valueOrNull;
        final nextState = next.valueOrNull;

        // Only save when transitioning from non-granted to granted
        if (previousState != LocationPermissionState.granted &&
            nextState == LocationPermissionState.granted) {
          // Permission just granted, save current location to local storage
          _saveCurrentLocationWhenGranted();
        }
      },
    );

    return ScreenUtilInit(
      designSize: const Size(375, 667), // iPhone X size
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        debugPrint('Building MaterialApp');
        return MaterialApp.router(
          title: AppConfig.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.light,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('en', 'US'), Locale('th', 'TH')],
          locale: const Locale('th', 'TH'),
          builder: (context, child) {
            // Apply responsive framework with fullscreen wrapper
            return SystemUIHelper.wrapWithFullscreen(
              child: ResponsiveBreakpoints.builder(
                child: Stack(
                  children: [
                    child!,
                    IgnorePointer(
                      ignoring: _isAppReady,
                      child: AnimatedOpacity(
                        opacity: _isAppReady ? 0 : 1,
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOut,
                        child: const SplashScreenWidget(),
                      ),
                    ),
                  ],
                ),
                breakpoints: ResponsiveConfig.breakpoints,
              ),
            );
          },
          routerConfig: ref.watch(routerProvider),
        );
      },
    );
  }
}
