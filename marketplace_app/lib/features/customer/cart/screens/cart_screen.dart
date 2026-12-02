import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../cart/providers/cart_provider.dart';
import '../../cart/models/cart_item_model.dart';
import 'package:cached_network_image/cached_network_image.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cartAsync = ref.watch(cartProvider);
    final cartTotal = ref.watch(cartTotalProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('আমার কার্ট'),
        actions: [
          cartAsync.whenOrNull(
            data: (items) => items.isNotEmpty
                ? TextButton(
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('কার্ট খালি করুন'),
                          content: const Text(
                            'সকল পণ্য কার্ট থেকে সরিয়ে দেওয়া হবে।',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('না'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text(
                                'হ্যাঁ',
                                style: TextStyle(color: AppColors.error),
                              ),
                            ),
                          ],
                        ),
                      );
                      if (confirm == true) {
                        await ref.read(cartProvider.notifier).clearCart();
                      }
                    },
                    child: const Text(
                      'সব সরান',
                      style: TextStyle(color: AppColors.error, fontSize: 13),
                    ),
                  )
                : const SizedBox.shrink(),
          ) ?? const SizedBox.shrink(),
          const SizedBox(width: 8),
        ],
      ),
      body: cartAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => BazarioErrorWidget(
          message: error.toString(),
          onRetry: () => ref.read(cartProvider.notifier).loadCart(),
        ),
        data: (items) {
          if (items.isEmpty) {
            return BazarioEmptyWidget(
              title: 'কার্ট খালি',
              subtitle: 'পণ্য যোগ করুন এবং সহজেই কেনাকাটা করুন।',
              icon: Icons.shopping_cart_outlined,
              actionLabel: 'পণ্য দেখুন',
              onAction: () => context.go(AppRoutes.home),
            );
          }
          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) =>
                      _CartItemTile(item: items[i]),
                ),
              ),

              // Order summary
              Container(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surfaceDark : Colors.white,
                  border: Border(
                    top: BorderSide(
                      color: isDark
                          ? AppColors.dividerDark
                          : AppColors.dividerLight,
                    ),
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'মোট (${items.length} পণ্য)',
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark
                                  ? AppColors.textSecondaryDark
                                  : AppColors.textSecondaryLight,
                            ),
                          ),
                          Text(
                            '${AppConstants.currencySymbol}${cartTotal.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () => context.push(AppRoutes.checkout),
                          child: Text(
                            'চেকআউট করুন  (${AppConstants.currencySymbol}${cartTotal.toStringAsFixed(0)})',
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CartItemTile extends ConsumerWidget {
  final CartItemModel item;
  const _CartItemTile({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final product = item.product;
    final isMaxStock = product != null && item.quantity >= product.stock;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
        ),
      ),
      child: Row(
        children: [
          // Product image
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 80,
              height: 80,
              child: product?.primaryImage.isNotEmpty == true
                  ? CachedNetworkImage(
                      imageUrl: product!.primaryImage,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => Container(
                        color: AppColors.backgroundLight,
                        child: const Icon(
                          Icons.image_not_supported_outlined,
                          color: AppColors.textHintLight,
                        ),
                      ),
                    )
                  : Container(
                      color: AppColors.backgroundLight,
                      child: const Icon(
                        Icons.inventory_2_outlined,
                        color: AppColors.textHintLight,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 12),

          // Product info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product?.title ?? 'পণ্য',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${AppConstants.currencySymbol}${product?.effectivePrice.toStringAsFixed(0) ?? '০'}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 8),

                // Quantity controls
                Row(
                  children: [
                    _MiniQtyBtn(
                      icon: Icons.remove_rounded,
                      onTap: () async {
                        await ref
                            .read(cartProvider.notifier)
                            .updateQuantity(item.id, item.quantity - 1);
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        '${item.quantity}',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppColors.textPrimaryDark
                              : AppColors.textPrimaryLight,
                        ),
                      ),
                    ),
                    _MiniQtyBtn(
                      icon: Icons.add_rounded,
                      isEnabled: !isMaxStock,
                      onTap: () async {
                        if (isMaxStock) {
                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('এই পণ্যের সর্বোচ্চ মজুদ (${product.stock}টি) কার্টে আছে'),
                              backgroundColor: AppColors.warning,
                              duration: const Duration(seconds: 2),
                            ),
                          );
                          return;
                        }
                        await ref
                            .read(cartProvider.notifier)
                            .updateQuantity(item.id, item.quantity + 1);
                      },
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () async {
                        await ref
                            .read(cartProvider.notifier)
                            .removeItem(item.id);
                      },
                      child: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.error,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniQtyBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isEnabled;

  const _MiniQtyBtn({
    required this.icon,
    required this.onTap,
    this.isEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: isEnabled
              ? AppColors.primaryContainer
              : (isDark ? AppColors.surfaceDark : AppColors.dividerLight.withValues(alpha: 0.5)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 16,
          color: isEnabled
              ? AppColors.primary
              : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
        ),
      ),
    );
  }
}
