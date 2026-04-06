enum _LayoutKind { user, store, admin, rider }

class NotificationBannerRouteResolver {
  NotificationBannerRouteResolver._();

  static bool shouldSuppressForPath(String path) {
    final normalized = path.toLowerCase();
    return normalized.contains('/track') || normalized.contains('tracking');
  }

  static String resolveTapTarget({
    required String currentPath,
    required String? notificationType,
  }) {
    final layout = _layoutFromPath(currentPath);
    final type = notificationType?.toLowerCase().trim();

    switch (type) {
      case 'order_status':
        return _orderPageForLayout(layout);
      case 'registration_store':
      case 'registration_rider':
        if (layout == _LayoutKind.admin) {
          return '/admin/report';
        }
        return _notificationPageForLayout(layout);
      case 'verify_store':
        return '/page/store/notification';
      case 'verify_rider':
        return '/page/rider/notification';
      default:
        return _notificationPageForLayout(layout);
    }
  }

  static _LayoutKind _layoutFromPath(String path) {
    if (path.startsWith('/page/store/')) return _LayoutKind.store;
    if (path.startsWith('/admin/')) return _LayoutKind.admin;
    if (path.startsWith('/page/rider/')) return _LayoutKind.rider;
    return _LayoutKind.user;
  }

  static String _orderPageForLayout(_LayoutKind layout) {
    switch (layout) {
      case _LayoutKind.user:
        return '/history';
      case _LayoutKind.store:
        return '/page/store/order';
      case _LayoutKind.admin:
        return '/admin/order';
      case _LayoutKind.rider:
        return '/page/rider/order';
    }
  }

  static String _notificationPageForLayout(_LayoutKind layout) {
    switch (layout) {
      case _LayoutKind.user:
        return '/notification';
      case _LayoutKind.store:
        return '/page/store/notification';
      case _LayoutKind.admin:
        return '/admin/notification';
      case _LayoutKind.rider:
        return '/page/rider/notification';
    }
  }
}
