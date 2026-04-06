import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/providers/router_provider.dart';
import 'package:mobile_app/core/storage/app_storage.dart';
import 'package:mobile_app/core/types/user_template_type.dart';

/// Template Type Notifier
/// Manages the current template type (user/store/admin) and navigation logic
class TemplateTypeNotifier extends StateNotifier<UserTemplateType> {
  TemplateTypeNotifier(this._appStorage, this._router)
    : super(UserTemplateType.user) {
    _initialize();
  }

  final AppStorage _appStorage;
  final GoRouter _router;

  /// Initialize template type from storage or current route
  Future<void> _initialize() async {
    final currentRoute = _router.routerDelegate.currentConfiguration.uri.path;
    final currentTemplateFromRoute = _getCurrentTemplateTypeFromRoute(
      currentRoute,
    );

    // Try to load from storage first
    final storedTemplate = await _appStorage.getCurrentTemplateType();

    // Use stored template if it exists and matches current route, otherwise use route
    final templateToUse = storedTemplate ?? currentTemplateFromRoute;

    state = templateToUse;
  }

  /// Get current template type from route
  UserTemplateType _getCurrentTemplateTypeFromRoute(String route) {
    if (route.startsWith('/page/store/')) {
      return UserTemplateType.store;
    } else if (route.startsWith('/admin/')) {
      return UserTemplateType.admin;
    } else if (route.startsWith('/page/rider/')) {
      return UserTemplateType.rider;
    } else {
      return UserTemplateType.user;
    }
  }

  /// Get default route for template type
  String getDefaultRouteForTemplate(UserTemplateType type) {
    switch (type) {
      case UserTemplateType.user:
        return '/';
      case UserTemplateType.store:
        return '/page/store/order';
      case UserTemplateType.admin:
        return '/admin/report';
      case UserTemplateType.rider:
        return '/page/rider/order';
    }
  }

  /// Get current template type from current route
  UserTemplateType getCurrentTemplateFromRoute() {
    final currentRoute = _router.routerDelegate.currentConfiguration.uri.path;
    return _getCurrentTemplateTypeFromRoute(currentRoute);
  }

  /// Check if should navigate to template
  /// Returns target route if navigation is needed, null if already in the same template
  String? shouldNavigateToTemplate(UserTemplateType template) {
    final currentRoute = _router.routerDelegate.currentConfiguration.uri.path;
    final currentTemplate = _getCurrentTemplateTypeFromRoute(currentRoute);

    // If already in the same template, don't navigate
    if (currentTemplate == template) {
      return null;
    }

    return getDefaultRouteForTemplate(template);
  }

  /// Navigate to route and save template type
  Future<void> navigateToRouteAndSave(
    String route,
    UserTemplateType template,
  ) async {
    // Save and update state first to avoid redirect reading stale template.
    state = template;
    await _appStorage.saveCurrentTemplateType(template);
    _router.go(route);
  }

  /// Update template type state (without navigation)
  /// Useful when route changes externally
  void updateTemplateFromRoute() {
    final currentTemplate = getCurrentTemplateFromRoute();
    if (state != currentTemplate) {
      state = currentTemplate;
    }
  }

  /// Reset persisted template and state to customer shell (e.g. after registration, cold start sync).
  Future<void> resetToUserTemplate() async {
    state = UserTemplateType.user;
    await _appStorage.saveCurrentTemplateType(UserTemplateType.user);
  }
}

/// Template Type Provider
final templateTypeProvider =
    StateNotifierProvider<TemplateTypeNotifier, UserTemplateType>((ref) {
      final router = ref.watch(routerProvider);
      final appStorage = AppStorage();
      return TemplateTypeNotifier(appStorage, router);
    });
