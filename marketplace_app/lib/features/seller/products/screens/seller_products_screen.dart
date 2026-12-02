import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../customer/product/models/product_model.dart';

final sellerProductsListProvider =
    FutureProvider<List<ProductModel>>((ref) async {
  final user = ref.watch(currentUserProvider);
  final client = ref.watch(supabaseClientProvider);
  try {
    if (user == null) return [];
    final res = await client
        .from('products')
        .select('*, categories(name)')
        .eq('seller_id', user.id)
        .order('created_at', ascending: false);
    final list = (res as List)
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return list;
  } catch (e) {
    return [];
  }
});

class SellerProductsScreen extends ConsumerWidget {
  const SellerProductsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final productsAsync = ref.watch(sellerProductsListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('আমার পণ্যসমূহ'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.addProduct),
        icon: const Icon(Icons.add_rounded),
        label: const Text('নতুন পণ্য'),
      ),
      body: productsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => BazarioErrorWidget(
          message: e.toString(),
          onRetry: () => ref.invalidate(sellerProductsListProvider),
        ),
        data: (products) {
          if (products.isEmpty) {
            return BazarioEmptyWidget(
              title: 'কোনো পণ্য নেই',
              subtitle: 'আপনার প্রথম পণ্য যোগ করুন।',
              icon: Icons.inventory_2_outlined,
              actionLabel: 'পণ্য যোগ করুন',
              onAction: () => context.push(AppRoutes.addProduct),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
            itemCount: products.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (ctx, i) {
              final p = products[i];
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.cardDark : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark
                        ? AppColors.dividerDark
                        : AppColors.dividerLight,
                  ),
                ),
                child: Row(
                  children: [
                    // Product image
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        width: 64,
                        height: 64,
                        child: p.primaryImage.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: p.primaryImage,
                                fit: BoxFit.cover,
                                errorWidget: (_, __, ___) => Container(
                                  color: AppColors.backgroundLight,
                                  child: const Icon(
                                    Icons.inventory_2_outlined,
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
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              color: isDark
                                  ? AppColors.textPrimaryDark
                                  : AppColors.textPrimaryLight,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${AppConstants.currencySymbol}${p.price.toStringAsFixed(0)} • স্টক: ${p.stock}',
                            style: TextStyle(
                              fontSize: 13,
                              color: isDark
                                  ? AppColors.textSecondaryDark
                                  : AppColors.textSecondaryLight,
                            ),
                          ),
                          const SizedBox(height: 4),
                          StatusBadge(
                            status: p.isActive ? 'active' : 'inactive',
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      onSelected: (v) async {
                        if (v == 'edit') {
                          context.push('/seller/products/edit/${p.id}');
                        } else if (v == 'toggle_status') {
                          final client = ref.read(supabaseClientProvider);
                          try {
                            await client
                                .from('products')
                                .update({'is_active': !p.isActive})
                                .eq('id', p.id);
                            ref.invalidate(sellerProductsListProvider);
                          } catch (e) {
                            debugPrint('Seller product toggle error: $e');
                          }
                        } else if (v == 'delete') {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (dCtx) => AlertDialog(
                              title: const Text('পণ্যটি মুছে ফেলুন'),
                              content: Text(
                                '"${p.title}" পণ্যটি কি নিশ্চিতভাবে মুছে ফেলতে চান?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(dCtx, false),
                                  child: const Text('না'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(dCtx, true),
                                  child: const Text(
                                    'হ্যাঁ, মুছুন',
                                    style: TextStyle(color: AppColors.error),
                                  ),
                                ),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            try {
                              final client = ref.read(supabaseClientProvider);
                              await client
                                  .from('products')
                                  .delete()
                                  .eq('id', p.id);
                              ref.invalidate(sellerProductsListProvider);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('পণ্যটি মুছে ফেলা হয়েছে।'),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            } catch (e) {
                              debugPrint('Seller product delete error: $e');
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('মুছে ফেলা সম্ভব হয়নি। অনুগ্রহ করে আবার চেষ্টা করুন।'),
                                    behavior: SnackBarBehavior.floating,
                                    backgroundColor: AppColors.error,
                                  ),
                                );
                              }
                            }
                          }
                        }
                      },
                      itemBuilder: (_) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit_outlined, size: 18),
                              SizedBox(width: 8),
                              Text('সম্পাদনা'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'toggle_status',
                          child: Row(
                            children: [
                              Icon(
                                p.isActive
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                size: 18,
                              ),
                              SizedBox(width: 8),
                              Text(p.isActive ? 'লুকিয়ে রাখুন' : 'সক্রিয় করুন'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(
                                Icons.delete_outline_rounded,
                                color: AppColors.error,
                                size: 18,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'মুছে ফেলুন',
                                style: TextStyle(color: AppColors.error),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
