import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mobile_app/core/providers/notification_count_provider.dart';
import 'package:mobile_app/core/providers/notification_push_list_sync_provider.dart';
import 'package:mobile_app/core/providers/router_provider.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/widget/notification_overlay.dart';
import 'package:mobile_app/features/order/presentation/pages/rider_order_tracking_page.dart';
import 'package:mobile_app/features/order/presentation/providers/rider_active_order_provider.dart';

class RiderLayout extends ConsumerStatefulWidget {
  final Widget child;

  const RiderLayout({super.key, required this.child});

  @override
  ConsumerState<RiderLayout> createState() => _RiderLayoutState();
}

class _RiderLayoutState extends ConsumerState<RiderLayout> {
  // Define routes for each tab
  final List<String> _routes = [
    '/page/rider/order',
    '/page/rider/history',
    '/page/rider/notification',
    '/page/rider/account',
  ];

  int _getSelectedIndex() {
    final router = ref.watch(routerProvider);
    final currentLocation = router.routerDelegate.currentConfiguration.uri.path;

    // Find index where route matches current location
    for (int i = 0; i < _routes.length; i++) {
      if (currentLocation == _routes[i] ||
          currentLocation.startsWith(_routes[i] + '/')) {
        return i;
      }
    }

    return 0; // default
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(notificationPushListSyncProvider);
    final activeOrderAsync = ref.watch(riderActiveOrderProvider);
    final isOrderTab = _getSelectedIndex() == 0;

    final bool shouldShowTrackOrder = activeOrderAsync.when(
      data: (order) => order != null && isOrderTab,
      loading: () => false,
      error: (_, __) => false,
    );

    final Widget bodyContent = activeOrderAsync.when(
      data: (order) {
        if (order != null && isOrderTab) {
          return RiderOrderTrackingPage(orderId: order.orderId.toString());
        }
        return widget.child;
      },
      loading: () => widget.child,
      error: (_, __) => widget.child,
    );

    return Scaffold(
      body: Stack(
        children: [
          bodyContent,
          NotificationOverlay(forceSuppress: shouldShowTrackOrder),
        ],
      ),
      bottomNavigationBar: shouldShowTrackOrder
          ? null
          : _buildBottomNavigationBar(),
    );
  }

  // Bottom Navigation Bar
  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            width: 0.5.w,
            color: Theme.of(context).brightness == Brightness.light
                ? Colors.grey.shade300
                : Colors.grey.shade800,
          ),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.only(top: 8.h, bottom: 25.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(0, Iconsax.note_21_copy, 'คำสั่งซื้อ'),
            _buildNavItem(1, Iconsax.clock_copy, 'ประวัติ'),
            _buildNavItem(2, Iconsax.notification_copy, 'การแจ้งเตือน'),
            _buildNavItem(3, Iconsax.profile_circle_copy, 'บัญชี'),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _getSelectedIndex() == index;
    final isNotification = index == 2; // Notification is at index 2
    final notificationCount = isNotification
        ? ref.watch(notificationCountNotifierProvider)
        : 0;

    return GestureDetector(
      onTap: () {
        // Change route when tab is tapped
        context.go(_routes[index]);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(
                icon,
                color: isSelected ? AppColors.primary : Colors.grey,
                size: 24.sp,
              ),
              if (isNotification && notificationCount > 0)
                Positioned(
                  right: 0.w,
                  top: -4.w,
                  child: Container(
                    padding: EdgeInsets.all(3.w),
                    decoration: const BoxDecoration(
                      color: AppColors.error,
                      shape: BoxShape.circle,
                    ),
                    constraints: BoxConstraints(
                      minWidth: 10.w,
                      minHeight: 10.w,
                    ),
                    child: Center(
                      child: Text(
                        // notificationCount > 99 ? '99+' : '$notificationCount',
                        '',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 5.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 1.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              color: isSelected ? AppColors.primary : Colors.grey,
              fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
