import 'package:go_router/go_router.dart';
import 'package:mobile_app/core/utils/page_transitions.dart';
import 'package:mobile_app/features/rider/presentation/pages/register_rider_page.dart';

/// Rider-related routes
class RiderRoutes {
  RiderRoutes._();

  static List<RouteBase> getRoutes() {
    return [
      GoRoute(
        path: '/rider/register',
        pageBuilder: (context, state) => PageTransitions.createTransitionPage(
          context: context,
          state: state,
          child: const RegisterRiderPage(),
          transitionType: PageTransitionType.slideRight,
          reverseTransitionDuration: const Duration(milliseconds: 300),
        ),
      ),
    ];
  }
}
