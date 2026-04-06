import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mobile_app/core/theme/app_colors.dart';

/// Maps backend `notification.type` to leading icon + accent color (read or unread).
class NotificationTypeVisuals {
  NotificationTypeVisuals._();

  static IconData iconFor(String? type) {
    return _for(type).icon;
  }

  /// Accent for the leading icon (same whether the notification is read or not).
  static Color accentFor(String? type) {
    return _for(type).accent;
  }

  static _Visual _for(String? type) {
    switch (type?.toLowerCase().trim()) {
      case 'order_status':
        return const _Visual(
          Iconsax.notification,
          Color.fromARGB(255, 230, 152, 8),
        );
      case 'registration_store':
        return const _Visual(Iconsax.shop_add, AppColors.warning);
      case 'registration_rider':
        return const _Visual(Iconsax.user_add, AppColors.info);
      case 'verify_store':
        return const _Visual(Iconsax.tick_circle, AppColors.success);
      case 'verify_rider':
        return const _Visual(Iconsax.verify, AppColors.success);
      // Legacy / generic fallbacks
      case 'order':
        return const _Visual(Iconsax.shopping_bag, AppColors.primary);
      case 'payment':
        return const _Visual(Iconsax.wallet, AppColors.info);
      case 'promotion':
        return const _Visual(Iconsax.gift, AppColors.accent);
      case 'system':
        return const _Visual(Iconsax.setting_2, AppColors.secondary);
      default:
        return const _Visual(Iconsax.notification, AppColors.primary);
    }
  }
}

class _Visual {
  const _Visual(this.icon, this.accent);
  final IconData icon;
  final Color accent;
}
