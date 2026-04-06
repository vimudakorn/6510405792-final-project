import 'package:go_router/go_router.dart';
import 'package:mobile_app/features/cart/presentation/pages/cart_list_page.dart';

/// Cart routes
class CartRoutes {
  CartRoutes._();

  static List<RouteBase> getRoutes() {
    return [
      GoRoute(
        path: '/cart',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: CartPage()),
      ),
    ];
  }
}
