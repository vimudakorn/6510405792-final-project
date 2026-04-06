import 'package:go_router/go_router.dart';
import 'package:mobile_app/features/auth/presentation/pages/login_page.dart';
import 'package:mobile_app/features/auth/presentation/pages/privacy_policy_page.dart';
import 'package:mobile_app/features/auth/presentation/pages/register_page.dart';
import 'package:mobile_app/features/auth/presentation/pages/terms_of_service_page.dart';

/// Authentication routes
class AuthRoutes {
  AuthRoutes._();

  static List<RouteBase> getRoutes() {
    return [
      GoRoute(
        path: '/auth/login',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: LoginPage()),
      ),
      GoRoute(
        path: '/auth/register',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: RegisterPage()),
      ),
      GoRoute(
        path: '/auth/legal/privacy',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: PrivacyPolicyPage()),
      ),
      GoRoute(
        path: '/auth/legal/terms',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: TermsOfServicePage()),
      ),
    ];
  }
}
