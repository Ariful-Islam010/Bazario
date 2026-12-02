import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../customer/profile/providers/profile_avatar_provider.dart';

// Seller stats provider
final sellerStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) {
    return {
      'totalProducts': 0,
      'totalOrders': 0,
      'totalRevenue': 0.0,
      'pendingOrders': 0,
    };
  }
  final client = ref.watch(supabaseClientProvider);
  try {
    final products = await client
        .from('products')
        .select('id')
        .eq('seller_id', user.id);
    final orders = await client
        .from('order_items')
        .select('price_at_purchase, quantity, item_status')
        .eq('seller_id', user.id);
    final totalRevenue = (orders as List).fold<double>(
      0.0,
      (sum, o) =>
          sum +
          (((o['price_at_purchase'] as num?)?.toDouble() ?? 0.0) *
              ((o['quantity'] as num?)?.toInt() ?? 1)),
    );
    final pendingOrders =
        orders.where((o) => o['item_status'] == 'pending').length;
    return {
      'totalProducts': (products as List).length,
      'totalOrders': orders.length,
      'totalRevenue': totalRevenue,
      'pendingOrders': pendingOrders,
    };
  } catch (e) {
    return {
      'totalProducts': 0,
      'totalOrders': 0,
      'totalRevenue': 0.0,
      'pendingOrders': 0,
    };
  }
});

class SellerDashboardScreen extends ConsumerWidget {
  const SellerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = ref.watch(currentUserProvider);
    final profileAsync = ref.watch(userProfileDetailsProvider);
    final profileData = profileAsync.valueOrNull;
    final isVerifiedSeller = profileData?['is_verified_seller'] == true;

    if (!isVerifiedSeller) {
      final shopName = (profileData?['shop_name'] as String? ?? '').trim();
      return Scaffold(
        appBar: AppBar(
          title: const Text('বিক্রেতা ড্যাশবোর্ড'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => context.pop(),
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.hourglass_top_rounded,
                    size: 64,
                    color: AppColors.warning,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  shopName.isNotEmpty ? shopName : 'আপনার দোকান',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'অ্যাকাউন্ট অ্যাডমিন অনুমোদনের অপেক্ষায় রয়েছে',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.warning,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                const Text(
                  'আপনার বিক্রেতা হিসেবে নিবন্ধনের আবেদনটি জমা হয়েছে। অ্যাডমিন পর্যালোচনা করে অনুমোদন দিলে আপনি এই ড্যাশবোর্ডে পণ্য যোগ ও অর্ডার পরিচালনা করতে পারবেন।',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: AppColors.textSecondaryLight,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () {
                        ref.invalidate(userProfileDetailsProvider);
                      },
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('স্ট্যাটাস রিফ্রেশ'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () => context.pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('প্রোফাইলে ফিরুন'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    final statsAsync = ref.watch(sellerStatsProvider);

    final rawName = profileData?['shop_name'] as String? ??
        user?.userMetadata?['shop_name'] as String? ??
        profileData?['full_name'] as String? ??
        user?.userMetadata?['full_name'] as String? ??
        'আমার দোকান';
    final name = rawName.trim().isNotEmpty ? rawName.trim() : 'আমার দোকান';

    final localAvatar = ref.watch(profileAvatarProvider);
    final userAvatar = user?.userMetadata?['avatar_url'] as String?;
    final avatar = localAvatar ?? userAvatar;

    ImageProvider? avatarImage;
    if (avatar != null && avatar.isNotEmpty) {
      if (avatar.startsWith('http://') || avatar.startsWith('https://')) {
        avatarImage = CachedNetworkImageProvider(avatar);
      } else {
        avatarImage = FileImage(File(avatar));
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('বিক্রেতা ড্যাশবোর্ড'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome card with Profile Photo
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: AppColors.sellerGradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.sellerPrimary.withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.push(AppRoutes.sellerEditProfile),
                    child: Stack(
                      children: [
                        Container(
                          width: 62,
                          height: 62,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.25),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                            image: avatarImage != null
                                ? DecorationImage(image: avatarImage, fit: BoxFit.cover)
                                : null,
                          ),
                          child: avatarImage == null
                              ? Center(
                                  child: Text(
                                    name.isNotEmpty ? name[0].toUpperCase() : 'S',
                                    style: const TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                )
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.edit,
                              size: 11,
                              color: AppColors.sellerPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'স্বাগতম!',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 17,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'আপনার দোকান পরিচালনা করুন',
                          style: TextStyle(color: Colors.white70, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () => context.push(AppRoutes.sellerEditProfile),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.edit_outlined, color: Colors.white, size: 14),
                          SizedBox(width: 4),
                          Text(
                            'এডিট',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Stats grid
            Text(
              'পরিসংখ্যান',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 14),

            statsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => const SizedBox(),
              data: (stats) {
                final totalRev = (stats['totalRevenue'] as num?)?.toDouble() ?? 0.0;
                return GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.15,
                  children: [
                    _StatCard(label: 'মোট পণ্য', value: '${stats['totalProducts'] ?? 0}', icon: Icons.inventory_2_rounded, color: AppColors.primary),
                    _StatCard(label: 'মোট অর্ডার', value: '${stats['totalOrders'] ?? 0}', icon: Icons.receipt_long_rounded, color: AppColors.info),
                    _StatCard(label: 'মোট আয়', value: '${AppConstants.currencySymbol}${totalRev.toStringAsFixed(0)}', icon: Icons.account_balance_wallet_rounded, color: AppColors.success),
                    _StatCard(label: 'অপেক্ষমান অর্ডার', value: '${stats['pendingOrders'] ?? 0}', icon: Icons.pending_actions_rounded, color: AppColors.warning),
                  ],
                );
              },
            ),

            const SizedBox(height: 24),

            // Quick actions
            Text(
              'দ্রুত অ্যাকশন',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 14),

            _QuickAction(
              icon: Icons.add_box_rounded,
              label: 'নতুন পণ্য যোগ করুন',
              subtitle: 'মোবাইল থেকে সরাসরি ছবি সহ নতুন পণ্য যুক্ত করুন',
              color: AppColors.primary,
              onTap: () => context.push(AppRoutes.addProduct),
            ),
            const SizedBox(height: 10),
            _QuickAction(
              icon: Icons.inventory_2_rounded,
              label: 'আমার পণ্যসমূহ',
              subtitle: 'পণ্যের তালিকা, ছবি ও স্টক ব্যবস্থাপনা',
              color: AppColors.sellerPrimary,
              onTap: () => context.push(AppRoutes.sellerProducts),
            ),
            const SizedBox(height: 10),
            _QuickAction(
              icon: Icons.local_shipping_rounded,
              label: 'অর্ডার ব্যবস্থাপনা',
              subtitle: 'আপনার কাছে আসা অর্ডারগুলো পরিচালনা করুন',
              color: AppColors.info,
              onTap: () => context.push(AppRoutes.sellerOrders),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? AppColors.dividerDark : AppColors.dividerLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(width: 38, height: 38, decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: color, size: 20)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight)),
              const SizedBox(height: 2),
              Text(label, style: TextStyle(fontSize: 11, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight), maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({required this.icon, required this.label, required this.subtitle, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isDark ? AppColors.dividerDark : AppColors.dividerLight),
        ),
        child: Row(children: [
          Container(width: 48, height: 48, decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: color, size: 24)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight)),
            const SizedBox(height: 2),
            Text(subtitle, style: TextStyle(fontSize: 12, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
          ])),
          Icon(Icons.chevron_right_rounded, color: isDark ? AppColors.textHintDark : AppColors.textHintLight),
        ]),
      ),
    );
  }
}
