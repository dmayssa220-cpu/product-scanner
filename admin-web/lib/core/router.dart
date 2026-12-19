import 'package:go_router/go_router.dart';

import '../features/auth/auth_viewmodel.dart';
import '../features/auth/login_view.dart';
import '../features/admin/profile_view.dart';
import '../features/admin/products_view.dart';
import '../features/admin/submissions_view.dart';
import '../features/admin/users_view.dart';
import '../features/dashboard/dashboard_view.dart';

GoRouter buildRouter(AuthViewModel auth) {
  return GoRouter(
    initialLocation: '/dashboard',
    refreshListenable: auth,
    redirect: (context, state) {
      if (auth.loading) return null;
      final loginRoute = state.matchedLocation == '/login';
      if (!auth.isAuthenticated) {
        return loginRoute ? null : '/login';
      }
      if (loginRoute) return '/dashboard';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginView(),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardView(),
      ),
      GoRoute(
        path: '/products',
        builder: (context, state) => const ProductsView(),
      ),
      GoRoute(
        path: '/users',
        builder: (context, state) => const UsersView(),
      ),
      GoRoute(
        path: '/submissions',
        builder: (context, state) => SubmissionsView(
          status: state.uri.queryParameters['status'],
        ),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileView(),
      ),
    ],
  );
}
