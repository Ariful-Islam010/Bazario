import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/auth/screens/onboarding_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/screens/forgot_password_screen.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/customer/home/screens/home_screen.dart';
import '../../features/customer/product/screens/product_detail_screen.dart';
import '../../features/customer/cart/screens/cart_screen.dart';
import '../../features/customer/checkout/screens/checkout_screen.dart';
import '../../features/customer/checkout/screens/order_success_screen.dart';
import '../../features/customer/orders/screens/orders_screen.dart';
import '../../features/customer/orders/screens/order_detail_screen.dart';
import '../../features/customer/search/screens/search_screen.dart';
import '../../features/customer/profile/screens/profile_screen.dart';
import '../../features/customer/profile/screens/edit_profile_screen.dart';
import '../../features/customer/profile/screens/address_screen.dart';
import '../../features/customer/home/screens/category_products_screen.dart';
import '../../features/seller/dashboard/screens/seller_dashboard_screen.dart';
import '../../features/seller/dashboard/screens/seller_edit_profile_screen.dart';
import '../../features/seller/products/screens/seller_products_screen.dart';
import '../../features/seller/products/screens/add_product_screen.dart';
import '../../features/seller/products/screens/edit_product_screen.dart';
import '../../features/seller/orders/screens/seller_orders_screen.dart';
import '../../features/customer/chat/screens/chat_list_screen.dart';
import '../../features/customer/chat/screens/chat_detail_screen.dart';
import '../../features/customer/wishlist/screens/wishlist_screen.dart';
import '../navigation/main_shell.dart';

// Route names
class AppRoutes {
  AppRoutes._();
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String wishlist = '/wishlist';
  static const String home = '/home';
  static const String productDetail = '/product/:id';
  static const String categoryProducts = '/category/:id';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String orderSuccess = '/order-success';
  static const String orders = '/orders';
  static const String orderDetail = '/order/:id';
  static const String search = '/search';
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String addresses = '/addresses';
  static const String messages = '/messages';
  static const String chatDetail = '/messages/:id';
  static const String sellerDashboard = '/seller/dashboard';
  static const String sellerEditProfile = '/seller/edit-profile';
  static const String sellerProducts = '/seller/products';
  static const String addProduct = '/seller/products/add';
  static const String editProduct = '/seller/products/edit/:id';
  static const String sellerOrders = '/seller/orders';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final user = ref.watch(currentUserProvider);
      final loc = state.matchedLocation;
      final isAuthRoute = loc == AppRoutes.login ||
          loc == AppRoutes.register ||
          loc == AppRoutes.forgotPassword ||
          loc == AppRoutes.onboarding ||
          loc == AppRoutes.splash;

      // Guest users cannot use the app without logging in
      if (user == null && !isAuthRoute) {
        return AppRoutes.login;
      }
      if (user != null && (loc == AppRoutes.login || loc == AppRoutes.register)) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: [
      // Splash
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),

      // Onboarding
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),

      // Auth
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),

      // Main Shell with Bottom Nav
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: AppRoutes.cart,
            builder: (context, state) => const CartScreen(),
          ),
          GoRoute(
            path: AppRoutes.messages,
            builder: (context, state) => const ChatListScreen(),
          ),
          GoRoute(
            path: AppRoutes.orders,
            builder: (context, state) => const OrdersScreen(),
          ),
          GoRoute(
            path: AppRoutes.profile,
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),

      // Product Detail (full screen)
      GoRoute(
        path: AppRoutes.productDetail,
        builder: (context, state) {
          final productId = state.pathParameters['id']!;
          return ProductDetailScreen(productId: productId);
        },
      ),

      // Category Products
      GoRoute(
        path: AppRoutes.categoryProducts,
        builder: (context, state) {
          final categoryId = state.pathParameters['id']!;
          final categoryName =
              state.uri.queryParameters['name'] ?? 'Category';
          return CategoryProductsScreen(
            categoryId: categoryId,
            categoryName: categoryName,
          );
        },
      ),

      // Checkout
      GoRoute(
        path: AppRoutes.checkout,
        builder: (context, state) => const CheckoutScreen(),
      ),
      GoRoute(
        path: AppRoutes.orderSuccess,
        builder: (context, state) {
          final orderId = state.uri.queryParameters['orderId'] ?? '';
          return OrderSuccessScreen(orderId: orderId);
        },
      ),

      // Order detail
      GoRoute(
        path: AppRoutes.orderDetail,
        builder: (context, state) {
          final orderId = state.pathParameters['id']!;
          return OrderDetailScreen(orderId: orderId);
        },
      ),

      // Search
      GoRoute(
        path: AppRoutes.search,
        builder: (context, state) {
          final query = state.uri.queryParameters['q'];
          return SearchScreen(initialQuery: query);
        },
      ),

      // Category filter route
      GoRoute(
        path: '/category/:id',
        builder: (context, state) {
          final query = state.uri.queryParameters['name'];
          return SearchScreen(initialQuery: query);
        },
      ),

      // Profile editing
      GoRoute(
        path: AppRoutes.editProfile,
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.addresses,
        builder: (context, state) => const AddressScreen(),
      ),
      GoRoute(
        path: AppRoutes.wishlist,
        builder: (context, state) => const WishlistScreen(),
      ),

      // Seller routes
      GoRoute(
        path: AppRoutes.sellerDashboard,
        builder: (context, state) => const SellerDashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.sellerEditProfile,
        builder: (context, state) => const SellerEditProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.sellerProducts,
        builder: (context, state) => const SellerProductsScreen(),
      ),
      GoRoute(
        path: AppRoutes.addProduct,
        builder: (context, state) => const AddProductScreen(),
      ),
      GoRoute(
        path: AppRoutes.editProduct,
        builder: (context, state) {
          final productId = state.pathParameters['id']!;
          return EditProductScreen(productId: productId);
        },
      ),
      GoRoute(
        path: AppRoutes.sellerOrders,
        builder: (context, state) => const SellerOrdersScreen(),
      ),
      GoRoute(
        path: AppRoutes.chatDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final name = state.uri.queryParameters['name'] ?? 'বার্তা';
          final avatar = state.uri.queryParameters['avatar'] ?? '';
          return ChatDetailScreen(
            conversationId: id,
            name: name,
            avatarUrl: avatar,
          );
        },
      ),
    ],
    errorBuilder: (context, state) => _ErrorScreen(error: state.error),
  );
});

class _ErrorScreen extends StatelessWidget {
  final Exception? error;
  const _ErrorScreen({this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            const Text('পেজটি পাওয়া যায়নি', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => context.go(AppRoutes.home),
              child: const Text('হোমে ফিরে যান'),
            ),
          ],
        ),
      ),
    );
  }
}
