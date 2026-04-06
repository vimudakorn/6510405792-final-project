import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/layout/admin_layout.dart';
import 'package:mobile_app/core/layout/main_layout.dart';
import 'package:mobile_app/core/layout/rider_layout.dart';
import 'package:mobile_app/core/layout/store_layout.dart';
import 'package:mobile_app/features/admin/presentation/pages/admin_behavior_deductions_page.dart';
import 'package:mobile_app/features/order/presentation/pages/admin_order_history_page.dart';
import 'package:mobile_app/features/admin/presentation/pages/admin_report_page.dart';
import 'package:mobile_app/features/admin/presentation/pages/admin_user_page.dart';
import 'package:mobile_app/features/admin/presentation/routes/admin_behavior_deductions_route_args.dart';
import 'package:mobile_app/features/notification/domain/types/notification_role.dart';
import 'package:mobile_app/features/notification/presentation/pages/notification_page.dart';
import 'package:mobile_app/features/order/presentation/pages/order_history_page.dart';
import 'package:mobile_app/features/order/presentation/pages/rider_order_history_page.dart';
import 'package:mobile_app/features/order/presentation/pages/store_order_page.dart';
import 'package:mobile_app/features/rider/presentation/pages/rider_home_page.dart';
import 'package:mobile_app/features/profile/presentation/pages/account_page.dart';
import 'package:mobile_app/features/profile/presentation/pages/account_role_form_page.dart';
import 'package:mobile_app/features/profile/presentation/pages/profile_edit_page.dart';
import 'package:mobile_app/features/store/presentation/pages/home_stores_page.dart';
import 'package:mobile_app/features/store/presentation/pages/store_detail_page.dart';

/// Main application routes (ShellRoutes and core routes)
class AppRoutes {
  AppRoutes._();

  static List<RouteBase> getRoutes() {
    return [
      ShellRoute(
        builder: (context, state, child) => MainLayout(child: child),
        routes: [
          GoRoute(
            path: '/',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: HomeStoresPage()),
          ),
          GoRoute(
            path: '/history',
            pageBuilder: (context, state) =>
                NoTransitionPage(child: OrderHistoryPage()),
          ),
          GoRoute(
            path: '/notification',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: NotificationPage(role: NotificationRole.user),
            ),
          ),
          GoRoute(
            path: '/account',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: AccountPage()),
          ),
        ],
      ),
      ShellRoute(
        builder: (context, state, child) => StoreLayout(child: child),
        routes: [
          GoRoute(
            path: '/page/store/order',
            pageBuilder: (context, state) =>
                NoTransitionPage(child: StoreOrderPage()),
          ),
          GoRoute(
            path: '/page/store/detail',
            pageBuilder: (context, state) =>
                NoTransitionPage(child: StoreDetailPage()),
          ),
          GoRoute(
            path: '/page/store/notification',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: NotificationPage(role: NotificationRole.store),
            ),
          ),
          GoRoute(
            path: '/page/store/account',
            pageBuilder: (context, state) =>
                NoTransitionPage(child: AccountPage()),
          ),
        ],
      ),
      ShellRoute(
        builder: (context, state, child) => AdminLayout(child: child),
        routes: [
          GoRoute(
            path: '/admin/report',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: AdminReportPage()),
          ),
          GoRoute(
            path: '/admin/order',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: AdminOrderHistoryPage()),
          ),
          GoRoute(
            path: '/admin/user',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: AdminUserPage()),
          ),
          GoRoute(
            path: '/admin/behavior-deductions',
            pageBuilder: (context, state) {
              final extra = state.extra;
              if (extra is! AdminBehaviorDeductionsRouteArgs) {
                return NoTransitionPage(
                  child: Scaffold(
                    appBar: AppBar(),
                    body: const Center(child: Text('ข้อมูลเส้นทางไม่ถูกต้อง')),
                  ),
                );
              }
              return NoTransitionPage(
                child: AdminBehaviorDeductionsPage(args: extra),
              );
            },
          ),
          GoRoute(
            path: '/admin/notification',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: NotificationPage(role: NotificationRole.admin),
            ),
          ),
          GoRoute(
            path: '/admin/account',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: AccountPage()),
          ),
        ],
      ),
      ShellRoute(
        builder: (context, state, child) => RiderLayout(child: child),
        routes: [
          GoRoute(
            path: '/page/rider/order',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: RiderHomePage()),
          ),
          GoRoute(
            path: '/page/rider/history',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: RiderOrderHistoryPage()),
          ),
          GoRoute(
            path: '/page/rider/notification',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: NotificationPage(role: NotificationRole.rider),
            ),
          ),
          GoRoute(
            path: '/page/rider/account',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: AccountPage()),
          ),
        ],
      ),
      GoRoute(
        path: '/account/form/profile',
        pageBuilder: (context, state) =>
            const MaterialPage(child: ProfileEditPage()),
      ),
      GoRoute(
        path: '/account/form/admin',
        pageBuilder: (context, state) =>
            const MaterialPage(child: AccountRoleFormPage(role: AccountFormRole.admin)),
      ),
      GoRoute(
        path: '/account/form/rider',
        pageBuilder: (context, state) =>
            const MaterialPage(child: AccountRoleFormPage(role: AccountFormRole.rider)),
      ),
    ];
  }
}
