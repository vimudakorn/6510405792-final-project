import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/types/transport_type.dart';
import 'package:mobile_app/core/utils/page_transitions.dart';
import 'package:mobile_app/features/store/domain/entities/store.dart';
import 'package:mobile_app/features/store/presentation/pages/edit_store_open_times_page.dart';
import 'package:mobile_app/features/store/presentation/pages/edit_store_page.dart';
import 'package:mobile_app/features/store/presentation/pages/home_stores_page.dart';
import 'package:mobile_app/features/store/presentation/pages/register_store_page.dart';
import 'package:mobile_app/features/store/presentation/pages/store_overview_page.dart';
import 'package:mobile_app/features/favorite_store/presentation/pages/favorite_stores_page.dart';
import 'package:mobile_app/features/menu/presentation/pages/store_menu_list_page.dart';

/// Store-related routes
class StoreRoutes {
  StoreRoutes._();

  static List<RouteBase> getRoutes() {
    return [
      GoRoute(
        path: '/store/register',
        pageBuilder: (context, state) => PageTransitions.createTransitionPage(
          context: context,
          state: state,
          child: const RegisterStorePage(),
          transitionType: PageTransitionType.slideRight,
          reverseTransitionDuration: const Duration(milliseconds: 300),
        ),
      ),
      GoRoute(
        path: '/store/edit',
        pageBuilder: (context, state) => PageTransitions.createTransitionPage(
          context: context,
          state: state,
          child: const EditStorePage(),
          transitionType: PageTransitionType.slideRight,
          reverseTransitionDuration: const Duration(milliseconds: 300),
        ),
      ),
      GoRoute(
        path: '/store/edit/open-times',
        pageBuilder: (context, state) => PageTransitions.createTransitionPage(
          context: context,
          state: state,
          child: const EditStoreOpenTimesPage(),
          transitionType: PageTransitionType.slideRight,
          reverseTransitionDuration: const Duration(milliseconds: 300),
        ),
      ),
      GoRoute(
        path: '/store/overview',
        pageBuilder: (context, state) {
          final store = state.extra as Store?;
          if (store == null) {
            return const NoTransitionPage(child: HomeStoresPage());
          }
          return PageTransitions.createTransitionPage(
            context: context,
            state: state,
            child: StoreOverviewPage(store: store),
            transitionType: PageTransitionType.slideRight,
            reverseTransitionDuration: const Duration(milliseconds: 300),
          );
        },
      ),
      GoRoute(
        path: '/favorite/stores',
        pageBuilder: (context, state) => PageTransitions.createTransitionPage(
          context: context,
          state: state,
          child: const FavoriteStoresPage(),
          transitionType: PageTransitionType.slideRight,
          reverseTransitionDuration: const Duration(milliseconds: 300),
        ),
      ),
      GoRoute(
        path: '/store/:storeId',
        pageBuilder: (context, state) {
          final storeId = state.pathParameters['storeId'] ?? '';
          // Validate that storeId is a number
          if (int.tryParse(storeId) == null) {
            // If not a number, redirect to home
            return const NoTransitionPage(child: HomeStoresPage());
          }
          final orderTypeStr =
              state.uri.queryParameters['orderType'] ?? 'delivery';
          final orderType =
              TransportType.fromString(orderTypeStr) ?? TransportType.delivery;
          return PageTransitions.createTransitionPage(
            context: context,
            state: state,
            child: StoreMenuListPage(
              storeId: storeId,
              orderType: orderType,
            ),
            transitionType: PageTransitionType.slideRight,
            reverseTransitionDuration: const Duration(milliseconds: 300),
          );
        },
      ),
    ];
  }
}
