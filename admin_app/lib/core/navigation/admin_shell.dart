import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../router/admin_router.dart';
import '../theme/admin_theme.dart';
import '../../features/auth/providers/admin_auth_provider.dart';

class AdminShell extends ConsumerWidget {
  final Widget child;
  const AdminShell({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).matchedLocation;
    final isWide = MediaQuery.of(context).size.width > 720;

    if (isWide) {
      return _WideLayout(location: location, ref: ref, child: child);
    } else {
      return _NarrowLayout(location: location, ref: ref, child: child);
    }
  }
}

// ─── Wide (Tablet/Desktop) Layout with Sidebar ───
class _WideLayout extends StatelessWidget {
  final String location;
  final Widget child;
  final WidgetRef ref;

  const _WideLayout({
    required this.location,
    required this.child,
    required this.ref,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // Sidebar
          Container(
            width: 260,
            decoration: const BoxDecoration(
              color: AdminColors.surface,
              border: Border(right: BorderSide(color: AdminColors.divider)),
            ),
            child: Column(
              children: [
                const SizedBox(height: 40),
                // Logo
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(gradient: AdminColors.primaryGradient, borderRadius: BorderRadius.circular(14)),
                        child: const Icon(Icons.shopping_bag_rounded, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 12),
                      const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Bazario', style: TextStyle(color: AdminColors.textPrimary, fontWeight: FontWeight.w800, fontSize: 18)),
                        Text('Admin Panel', style: TextStyle(color: AdminColors.textSecondary, fontSize: 11)),
                      ]),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                const Divider(color: AdminColors.divider),
                const SizedBox(height: 8),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: [
                      _SideNavItem(icon: Icons.dashboard_rounded, label: 'ড্যাশবোর্ড', route: AdminRoutes.dashboard, currentLocation: location),
                      _SideNavItem(icon: Icons.store_rounded, label: 'বিক্রেতা', route: AdminRoutes.sellers, currentLocation: location),
                      _SideNavItem(icon: Icons.inventory_2_rounded, label: 'পণ্য', route: AdminRoutes.products, currentLocation: location),
                      _SideNavItem(icon: Icons.category_rounded, label: 'ক্যাটাগরি', route: AdminRoutes.categories, currentLocation: location),
                      _SideNavItem(icon: Icons.receipt_long_rounded, label: 'অর্ডার', route: AdminRoutes.orders, currentLocation: location),
                      _SideNavItem(icon: Icons.image_rounded, label: 'ব্যানার', route: AdminRoutes.banners, currentLocation: location),
                    ],
                  ),
                ),

                // Sign out
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: GestureDetector(
                    onTap: () => ref.read(adminAuthControllerProvider.notifier).signOut(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(color: AdminColors.errorBg, borderRadius: BorderRadius.circular(12)),
                      child: const Row(children: [
                        Icon(Icons.logout_rounded, color: AdminColors.error, size: 20),
                        SizedBox(width: 12),
                        Text('সাইন আউট', style: TextStyle(color: AdminColors.error, fontWeight: FontWeight.w600)),
                      ]),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Main content
          Expanded(child: child),
        ],
      ),
    );
  }
}

// ─── Narrow (Phone) Layout with Bottom Nav ───
class _NarrowLayout extends StatelessWidget {
  final String location;
  final Widget child;
  final WidgetRef ref;

  const _NarrowLayout({
    required this.location,
    required this.child,
    required this.ref,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AdminColors.surface,
          border: Border(top: BorderSide(color: AdminColors.divider)),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _BottomNavItem(icon: Icons.dashboard_rounded, label: 'ড্যাশবোর্ড', route: AdminRoutes.dashboard, location: location),
              _BottomNavItem(icon: Icons.store_rounded, label: 'বিক্রেতা', route: AdminRoutes.sellers, location: location),
              _BottomNavItem(icon: Icons.inventory_2_rounded, label: 'পণ্য', route: AdminRoutes.products, location: location),
              _BottomNavItem(icon: Icons.receipt_long_rounded, label: 'অর্ডার', route: AdminRoutes.orders, location: location),
              _BottomNavItem(icon: Icons.category_rounded, label: 'ক্যাটাগরি', route: AdminRoutes.categories, location: location),
            ],
          ),
        ),
      ),
    );
  }
}

class _SideNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String route;
  final String currentLocation;

  const _SideNavItem({required this.icon, required this.label, required this.route, required this.currentLocation});

  @override
  Widget build(BuildContext context) {
    final isSelected = currentLocation.startsWith(route);
    return GestureDetector(
      onTap: () => context.go(route),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AdminColors.primary.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? AdminColors.primary.withValues(alpha: 0.25) : Colors.transparent),
        ),
        child: Row(children: [
          Icon(icon, size: 20, color: isSelected ? AdminColors.primary : AdminColors.textSecondary),
          const SizedBox(width: 12),
          Text(label, style: TextStyle(color: isSelected ? AdminColors.primary : AdminColors.textSecondary, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500, fontSize: 14)),
        ]),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String route;
  final String location;

  const _BottomNavItem({required this.icon, required this.label, required this.route, required this.location});

  @override
  Widget build(BuildContext context) {
    final isSelected = location.startsWith(route);
    return GestureDetector(
      onTap: () => context.go(route),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 22, color: isSelected ? AdminColors.primary : AdminColors.textSecondary),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 10, color: isSelected ? AdminColors.primary : AdminColors.textSecondary, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400)),
        ]),
      ),
    );
  }
}
