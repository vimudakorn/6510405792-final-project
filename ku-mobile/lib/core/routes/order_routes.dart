import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/utils/page_transitions.dart';
import 'package:mobile_app/core/types/payment_type.dart';
import 'package:mobile_app/features/cart/presentation/pages/checkout_page.dart';
import 'package:mobile_app/features/cart/presentation/pages/payment_select_page.dart';
import 'package:mobile_app/features/order/presentation/pages/admin_order_detail_page.dart';
import 'package:mobile_app/features/order/presentation/pages/order_detail_page.dart';
import 'package:mobile_app/features/order/presentation/pages/rider_order_detail_page.dart';
import 'package:mobile_app/features/order/presentation/pages/rider_order_finding_page.dart';
import 'package:mobile_app/features/order/presentation/pages/store_order_detail.dart';
import 'package:mobile_app/features/review/presentation/pages/rider_review_page.dart';
import 'package:mobile_app/features/review/presentation/pages/store_review_page.dart';
import 'package:mobile_app/features/order/presentation/pages/track_order_page.dart';

/// Order-related routes
class OrderRoutes {
  OrderRoutes._();

  static List<RouteBase> getRoutes() {
    return [
      GoRoute(
        path: '/order/:orderId',
        pageBuilder: (context, state) {
          final orderId = state.pathParameters['orderId'] ?? '';
          return PageTransitions.createTransitionPage(
            context: context,
            state: state,
            child: OrderDetailPage(orderId: orderId),
            transitionType: PageTransitionType.slideRight,
            reverseTransitionDuration: const Duration(milliseconds: 300),
          );
        },
        routes: [
          GoRoute(
            path: 'track',
            pageBuilder: (context, state) {
              final orderId = state.pathParameters['orderId'] ?? '';
              return PageTransitions.createTransitionPage(
                context: context,
                state: state,
                child: TrackOrderPage(orderId: orderId),
                transitionType: PageTransitionType.slideRight,
                reverseTransitionDuration: const Duration(milliseconds: 300),
              );
            },
          ),
          GoRoute(
            path: 'review',
            pageBuilder: (context, state) {
              final orderId = state.pathParameters['orderId'] ?? '';
              final autoRoute =
                  state.uri.queryParameters['autoRoute'] == 'true';
              return PageTransitions.createTransitionPage(
                context: context,
                state: state,
                child: RiderReviewPage(orderId: orderId, autoRoute: autoRoute),
                transitionType: PageTransitionType.slideRight,
                reverseTransitionDuration: const Duration(milliseconds: 300),
              );
            },
          ),
          GoRoute(
            path: 'store-review',
            pageBuilder: (context, state) {
              final orderId = state.pathParameters['orderId'] ?? '';
              return PageTransitions.createTransitionPage(
                context: context,
                state: state,
                child: StoreReviewPage(orderId: orderId),
                transitionType: PageTransitionType.slideRight,
                reverseTransitionDuration: const Duration(milliseconds: 300),
              );
            },
          ),
        ],
      ),
      GoRoute(
        path: '/order/checkout/:cartId',
        pageBuilder: (context, state) {
          final cartId = state.pathParameters['cartId'] ?? '';
          return PageTransitions.createTransitionPage(
            context: context,
            state: state,
            child: CheckoutPage(cartId: cartId),
            transitionType: PageTransitionType.slideRight,
            reverseTransitionDuration: const Duration(milliseconds: 300),
          );
        },
      ),
      GoRoute(
        path: '/order/payment-select/:cartId',
        pageBuilder: (context, state) {
          final cartId = state.pathParameters['cartId'] ?? '';
          final selectedPaymentType =
              state.uri.queryParameters['selectedPaymentType'];
          final paymentType = selectedPaymentType != null
              ? PaymentType.fromString(selectedPaymentType)
              : null;
          return PageTransitions.createTransitionPage(
            context: context,
            state: state,
            child: PaymentSelectPage(
              cartId: cartId,
              selectedPaymentType: paymentType,
            ),
            transitionType: PageTransitionType.slideRight,
            reverseTransitionDuration: const Duration(milliseconds: 300),
          );
        },
      ),
      GoRoute(
        path: '/order/store/:orderId',
        pageBuilder: (context, state) {
          final orderId = state.pathParameters['orderId'] ?? '';
          return NoTransitionPage(
            child: StoreOrderDetailPage(orderId: orderId),
          );
        },
      ),
      GoRoute(
        path: '/order/admin/:orderId',
        pageBuilder: (context, state) {
          final orderId = state.pathParameters['orderId'] ?? '';
          return NoTransitionPage(
            child: AdminOrderDetailPage(orderId: orderId),
          );
        },
      ),
      GoRoute(
        path: '/order/rider',
        redirect: (context, state) {
          final p = state.uri.path;
          if (p == '/order/rider' || p == '/order/rider/') {
            return '/order/rider/finding';
          }
          return null;
        },
        routes: [
          GoRoute(
            path: 'finding',
            pageBuilder: (context, state) =>
                PageTransitions.createTransitionPage(
              context: context,
              state: state,
              child: RiderOrderFindingPage(),
              transitionType: PageTransitionType.slideRight,
              reverseTransitionDuration: const Duration(milliseconds: 300),
            ),
          ),
          GoRoute(
            path: ':orderId',
            pageBuilder: (context, state) {
              final orderId = state.pathParameters['orderId'] ?? '';
              return NoTransitionPage(
                child: RiderOrderDetailPage(orderId: orderId),
              );
            },
          ),
        ],
      ),
    ];
  }
}
