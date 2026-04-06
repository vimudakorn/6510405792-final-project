import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/core/utils/page_transitions.dart';
import 'package:mobile_app/features/menu/presentation/pages/form_attribute_page.dart';
import 'package:mobile_app/features/menu/presentation/pages/form_menu_page.dart';
import 'package:mobile_app/features/menu/presentation/pages/store_menu_detail_page.dart';

/// Menu-related routes
class MenuRoutes {
  MenuRoutes._();

  static List<RouteBase> getRoutes() {
    return [
      GoRoute(
        path: '/menu/create',
        pageBuilder: (context, state) => PageTransitions.createTransitionPage(
          context: context,
          state: state,
          child: const FormMenuPage(),
          transitionType: PageTransitionType.slideRight,
          reverseTransitionDuration: const Duration(milliseconds: 300),
        ),
      ),
      GoRoute(
        path: '/menu/edit/:menuId',
        pageBuilder: (context, state) {
          final menuId = state.pathParameters['menuId'] ?? '';
          return PageTransitions.createTransitionPage(
            context: context,
            state: state,
            child: FormMenuPage(menuId: menuId),
            transitionType: PageTransitionType.slideRight,
            reverseTransitionDuration: const Duration(milliseconds: 300),
          );
        },
      ),
      GoRoute(
        path: '/menu/:menuId/attribute',
        pageBuilder: (context, state) {
          final menuId = state.pathParameters['menuId'] ?? '';
          // Get initialAttribute from extra if provided
          final initialAttribute = state.extra as AttributeFormData?;
          return PageTransitions.createTransitionPage(
            context: context,
            state: state,
            child: FormAttributePage(
              menuId: menuId,
              attributeIndex: null,
              initialAttribute: initialAttribute,
            ),
            transitionType: PageTransitionType.slideRight,
            reverseTransitionDuration: const Duration(milliseconds: 300),
          );
        },
      ),
      GoRoute(
        path: '/menu/:menuId/attribute/:attributeIndex',
        pageBuilder: (context, state) {
          final menuId = state.pathParameters['menuId'] ?? '';
          final attributeIndexStr =
              state.pathParameters['attributeIndex'] ?? '';
          final attributeIndex = int.tryParse(attributeIndexStr);
          // Get initialAttribute from extra if provided
          final initialAttribute = state.extra as AttributeFormData?;
          return PageTransitions.createTransitionPage(
            context: context,
            state: state,
            child: FormAttributePage(
              menuId: menuId,
              attributeIndex: attributeIndex,
              initialAttribute: initialAttribute,
            ),
            transitionType: PageTransitionType.slideRight,
            reverseTransitionDuration: const Duration(milliseconds: 300),
          );
        },
      ),
      GoRoute(
        path: '/menu/:menuId',
        pageBuilder: (context, state) {
          final menuId = state.pathParameters['menuId'] ?? '';
          final extra = state.extra as Map<String, dynamic>?;
          final storeId = extra?['storeId'] as String? ?? '0';
          final orderType =
              TransportType.fromString(extra?['orderType'] as String?) ??
              TransportType.delivery;
          final cartId = extra?['cartId'] as int?;
          final cartItemId = extra?['cartItemId'] as int?;
          final initialQuantity = extra?['initialQuantity'] as int?;
          final initialAttributeValueIds =
              (extra?['initialAttributeValueIds'] as List<dynamic>?)
                  ?.map((e) => e as int)
                  .toList();
          return PageTransitions.createTransitionPage(
            context: context,
            state: state,
            child: StoreMenuDetailPage(
              menuId: menuId,
              storeId: storeId,
              orderType: orderType,
              cartId: cartId,
              cartItemId: cartItemId,
              initialQuantity: initialQuantity,
              initialAttributeValueIds: initialAttributeValueIds,
            ),
            transitionType: PageTransitionType.slideRight,
            reverseTransitionDuration: const Duration(milliseconds: 300),
          );
        },
      ),
    ];
  }
}
