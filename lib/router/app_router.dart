import 'package:go_router/go_router.dart';
import 'package:student/providers/role_provider.dart';
import 'package:student/screens/fee_defaulter_report_screen.dart';
import 'package:student/screens/home_screen.dart';

/// Named route paths for the application.
abstract final class AppRoutes {
  static const String home = '/';
  static const String feeDefaulters = '/fee-defaulters';
}

/// Builds the [GoRouter] with role-based redirect guard middleware.
GoRouter createAppRouter(RoleProvider roleProvider) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: roleProvider,
    redirect: (context, state) {
      final isFeeReportRoute = state.matchedLocation == AppRoutes.feeDefaulters;
      if (isFeeReportRoute && !roleProvider.isSchoolAdmin) {
        return '${AppRoutes.home}?accessDenied=1';
      }
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) {
          final accessDenied = state.uri.queryParameters['accessDenied'] == '1';
          return HomeScreen(accessDenied: accessDenied);
        },
      ),
      GoRoute(
        path: AppRoutes.feeDefaulters,
        builder: (context, state) => const FeeDefaulterReportScreen(),
      ),
    ],
  );
}
