import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/customer/cart/providers/cart_provider.dart';
import '../../features/customer/chat/providers/chat_provider.dart';
import '../../shared/widgets/messenger_icon.dart';
import '../router/app_router.dart';
import '../theme/app_colors.dart';

class MainShell extends ConsumerWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  int _locationToIndex(String location) {
    if (location.startsWith('/home')) return 0;
    if (location.startsWith('/cart')) return 1;
    if (location.startsWith('/messages')) return 2;
    if (location.startsWith('/orders')) return 3;
    if (location.startsWith('/profile')) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).matchedLocation;
    final currentIndex = _locationToIndex(location);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cartCount = ref.watch(cartItemCountProvider);
    final unreadMessagesCount = ref.watch(unreadChatCountProvider);
    final selectedColor = isDark ? AppColors.primaryLight : AppColors.primary;
    final unselectedColor = isDark ? AppColors.textHintDark : AppColors.textHintLight;

    return PopScope(
      canPop: currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (currentIndex != 0) {
          context.go(AppRoutes.home);
        }
      },
      child: Scaffold(
        body: child,
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
            border: Border(
              top: BorderSide(
                color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
                width: 1,
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _NavItem(
                    icon: Icons.home_rounded,
                    label: 'হোম',
                    isSelected: currentIndex == 0,
                    onTap: () => context.go(AppRoutes.home),
                  ),
                  _NavItem(
                    icon: Icons.shopping_cart_rounded,
                    label: 'কার্ট',
                    isSelected: currentIndex == 1,
                    badgeCount: cartCount,
                    onTap: () => context.go(AppRoutes.cart),
                  ),
                  _NavItem(
                    customIcon: MessengerIcon(
                      size: 24,
                      color: currentIndex == 2 ? selectedColor : unselectedColor,
                    ),
                    label: 'মেসেজ',
                    isSelected: currentIndex == 2,
                    badgeCount: unreadMessagesCount,
                    badgeColor: const Color(0xFFE91E63),
                    onTap: () => context.go(AppRoutes.messages),
                  ),
                  _NavItem(
                    icon: Icons.receipt_long_rounded,
                    label: 'অর্ডার',
                    isSelected: currentIndex == 3,
                    onTap: () => context.go(AppRoutes.orders),
                  ),
                  _NavItem(
                    icon: Icons.person_rounded,
                    label: 'প্রোফাইল',
                    isSelected: currentIndex == 4,
                    onTap: () => context.go(AppRoutes.profile),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData? icon;
  final Widget? customIcon;
  final String label;
  final bool isSelected;
  final int badgeCount;
  final Color? badgeColor;
  final VoidCallback onTap;

  const _NavItem({
    this.icon,
    this.customIcon,
    required this.label,
    required this.isSelected,
    this.badgeCount = 0,
    this.badgeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedColor =
        isDark ? AppColors.primaryLight : AppColors.primary;
    final unselectedColor =
        isDark ? AppColors.textHintDark : AppColors.textHintLight;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark
                    ? AppColors.primaryLight.withValues(alpha: 0.15)
                    : AppColors.primaryContainer)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                customIcon ??
                    Icon(
                      icon,
                      size: 24,
                      color: isSelected ? selectedColor : unselectedColor,
                    ),
                if (badgeCount > 0)
                  Positioned(
                    top: -4,
                    right: -7,
                    child: AnimatedScale(
                      scale: 1.0,
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.elasticOut,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4.5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: badgeColor ?? AppColors.error,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isDark ? AppColors.surfaceDark : Colors.white,
                            width: 1.5,
                          ),
                          boxShadow: [
                            if (badgeColor != null)
                              BoxShadow(
                                color: badgeColor!.withValues(alpha: 0.4),
                                blurRadius: 4,
                                offset: const Offset(0, 1),
                              ),
                          ],
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Center(
                          child: Text(
                            badgeCount > 99 ? '99+' : badgeCount.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              height: 1.1,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight:
                    isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? selectedColor : unselectedColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
