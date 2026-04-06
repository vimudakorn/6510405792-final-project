import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:mobile_app/core/providers/notification_count_provider.dart';
import 'package:mobile_app/core/providers/notification_push_list_sync_provider.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/widget/notification_overlay.dart';

class AdminLayout extends ConsumerStatefulWidget {
  final Widget child;

  const AdminLayout({super.key, required this.child});

  @override
  ConsumerState<AdminLayout> createState() => _AdminLayoutState();
}

class _AdminLayoutState extends ConsumerState<AdminLayout> {
  int _selectedIndex = 0;

  // Define routes for each tab
  final List<String> _routes = [
    '/admin/report',
    '/admin/order',
    '/admin/user',
    '/admin/notification',
    '/admin/account',
  ];

  @override
  Widget build(BuildContext context) {
    ref.watch(notificationPushListSyncProvider);
    return Scaffold(
      body: Stack(
        children: [
          widget.child,
          const NotificationOverlay(),
        ],
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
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
            _buildNavItem(0, Iconsax.document_copy, 'รายงาน'),
            _buildNavItem(1, Iconsax.shop_copy, 'คำสั่งซื้อ'),
            _buildNavItem(2, Iconsax.user_copy, 'ผู้ใช้งาน'),
            _buildNavItem(3, Iconsax.notification_copy, 'การแจ้งเตือน'),
            _buildNavItem(4, Iconsax.profile_circle_copy, 'บัญชี'),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _selectedIndex == index;
    final isNotification = index == 3; // Notification is at index 3
    final notificationCount = isNotification
        ? ref.watch(notificationCountNotifierProvider)
        : 0;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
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
