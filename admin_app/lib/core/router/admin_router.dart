import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/providers/admin_auth_provider.dart';
import '../../features/auth/screens/admin_login_screen.dart';
import '../../features/dashboard/screens/admin_dashboard_screen.dart';
import '../../features/sellers/screens/sellers_screen.dart';
import '../../features/products/screens/admin_products_screen.dart';
import '../../features/categories/screens/categories_screen.dart';
import '../../features/orders/screens/admin_orders_screen.dart';
import '../../features/banners/screens/banners_screen.dart';
import '../navigation/admin_shell.dart';

class AdminRoutes {
  AdminRoutes._();
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String sellers = '/sellers';
  static const String products = '/products';
  static const String categories = '/categories';
  static const String orders = '/orders';
  static const String banners = '/banners';
}

final adminRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(adminAuthStateProvider);

  return GoRouter(
    initialLocation: AdminRoutes.login,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final client = ref.watch(adminSupabaseClientProvider);
      final isAuthenticated = client.auth.currentUser != null || authState.valueOrNull != null;
      final isLoginRoute = state.matchedLocation == AdminRoutes.login;

      if (!isAuthenticated && !isLoginRoute) return AdminRoutes.login;
      if (isAuthenticated && isLoginRoute) return AdminRoutes.dashboard;
      return null;
    },
    routes: [
      GoRoute(
        path: AdminRoutes.login,
        builder: (_, __) => const AdminLoginScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => AdminShell(child: child),
        routes: [
          GoRoute(path: AdminRoutes.dashboard, builder: (_, __) => const AdminDashboardScreen()),
          GoRoute(path: AdminRoutes.sellers, builder: (_, __) => const SellersScreen()),
          GoRoute(path: AdminRoutes.products, builder: (_, __) => const AdminProductsScreen()),
          GoRoute(path: AdminRoutes.categories, builder: (_, __) => const CategoriesScreen()),
          GoRoute(path: AdminRoutes.orders, builder: (_, __) => const AdminOrdersScreen()),
          GoRoute(path: AdminRoutes.banners, builder: (_, __) => const BannersScreen()),
        ],
      ),
    ],
    errorBuilder: (_, state) => Scaffold(body: Center(child: Text('Error: ${state.error}'))),
  );
});
