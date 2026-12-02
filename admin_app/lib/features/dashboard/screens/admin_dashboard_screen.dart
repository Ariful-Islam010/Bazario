import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/admin_constants.dart';
import '../../../core/router/admin_router.dart';
import '../../../core/theme/admin_theme.dart';
import '../../auth/providers/admin_auth_provider.dart';

// Platform stats provider
final platformStatsProvider =
    FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
  final client = ref.watch(adminSupabaseClientProvider);
  try {
    final profilesRes = await client
        .from('profiles')
        .select('id, role, shop_name, is_verified_seller');
    final allProfiles =
        (profilesRes as List).map((e) => e as Map<String, dynamic>).toList();

    final usersCount =
        allProfiles.where((p) => p['role'] == 'customer').length;
    final verifiedSellers =
        allProfiles.where((p) => p['is_verified_seller'] == true).length;
    final pendingSellers = allProfiles.where((p) {
      final role = (p['role'] as String? ?? '').toLowerCase();
      final shopName = (p['shop_name'] as String? ?? '').trim();
      final isVerified = p['is_verified_seller'] == true;
      if (role == 'admin') return false;
      return !isVerified && (role == 'seller' || shopName.isNotEmpty);
    }).length;

    final products = await client.from('products').select('id');
    final orders =
        await client.from('orders').select('total_amount, order_status');
    final totalRevenue = (orders as List).fold<double>(
        0, (s, o) => s + (o['total_amount'] as num).toDouble());
    final pendingOrders =
        orders.where((o) => o['order_status'] == 'pending').length;

    return {
      'users': usersCount,
      'sellers': verifiedSellers,
      'pendingSellers': pendingSellers,
      'products': (products as List).length,
      'totalOrders': orders.length,
      'totalRevenue': totalRevenue,
      'pendingOrders': pendingOrders,
    };
  } catch (e) {
    return {
      'users': 0,
      'sellers': 0,
      'pendingSellers': 0,
      'products': 0,
      'totalOrders': 0,
      'totalRevenue': 0.0,
      'pendingOrders': 0
    };
  }
});

final recentOrdersProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final client = ref.watch(adminSupabaseClientProvider);
  try {
    final res = await client
        .from('orders')
        .select('id, total_amount, order_status, created_at, profiles(full_name)')
        .order('created_at', ascending: false)
        .limit(8);
    return (res as List).map((e) => e as Map<String, dynamic>).toList();
  } catch (e) {
    return [];
  }
});

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(platformStatsProvider);
    final recentOrdersAsync = ref.watch(recentOrdersProvider);

    return Scaffold(
      backgroundColor: AdminColors.background,
      appBar: AppBar(
        backgroundColor: AdminColors.surface,
        elevation: 0,
        title: const Text(
          'ড্যাশবোর্ড',
          style: TextStyle(
            color: AdminColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded,
                color: AdminColors.textSecondary),
            onPressed: () {
              ref.invalidate(platformStatsProvider);
              ref.invalidate(recentOrdersProvider);
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('প্ল্যাটফর্ম পরিসংখ্যান',
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AdminColors.textPrimary)),
                  Text(_todayDate(),
                      style: const TextStyle(
                          color: AdminColors.textSecondary, fontSize: 13)),
                ]),
              ],
            ),

            const SizedBox(height: 20),

            // Pending sellers alert banner if any
            statsAsync.maybeWhen(
              data: (stats) {
                final pendingSellers = stats['pendingSellers'] as int? ?? 0;
                if (pendingSellers <= 0) return const SizedBox.shrink();
                return Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AdminColors.warning.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AdminColors.warning.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AdminColors.warning.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.hourglass_top_rounded,
                            color: AdminColors.warning, size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$pendingSellers টি অপেক্ষমান বিক্রেতা আবেদন',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AdminColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'নতুন বিক্রেতা হিসেবে অনুমোদন পেতে অপেক্ষা করছে',
                              style: TextStyle(
                                fontSize: 12,
                                color: AdminColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () => context.go(AdminRoutes.sellers),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AdminColors.warning,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('পর্যালোচনা',
                            style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                );
              },
              orElse: () => const SizedBox.shrink(),
            ),

            // Stats grid
            statsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => const Center(
                  child: Text('ডেটা লোড করতে ব্যর্থ',
                      style: TextStyle(color: AdminColors.error))),
              data: (stats) => Column(
                children: [
                  // Row 1
                  Row(children: [
                    Expanded(
                        child: _StatCard(
                            label: 'মোট গ্রাহক',
                            value: '${stats['users']}',
                            icon: Icons.people_rounded,
                            color: AdminColors.primary,
                            bgColor:
                                AdminColors.primary.withValues(alpha: 0.12))),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _StatCard(
                      label: 'ভেরিফাইড বিক্রেতা',
                      value: '${stats['sellers']}',
                      icon: Icons.store_rounded,
                      color: AdminColors.success,
                      bgColor: AdminColors.successBg,
                      onTap: () => context.go(AdminRoutes.sellers),
                    )),
                  ]),
                  const SizedBox(height: 12),
                  // Row 2
                  Row(children: [
                    Expanded(
                        child: _StatCard(
                      label: 'মোট পণ্য',
                      value: '${stats['products']}',
                      icon: Icons.inventory_2_rounded,
                      color: AdminColors.amber,
                      bgColor: AdminColors.amberBg,
                      onTap: () => context.go(AdminRoutes.products),
                    )),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _StatCard(
                      label: 'মোট অর্ডার',
                      value: '${stats['totalOrders']}',
                      icon: Icons.receipt_long_rounded,
                      color: AdminColors.info,
                      bgColor: AdminColors.infoBg,
                      onTap: () => context.go(AdminRoutes.orders),
                    )),
                  ]),
                  const SizedBox(height: 12),
                  // Revenue full width
                  _RevenueCard(
                      revenue: stats['totalRevenue'] as double,
                      pending: stats['pendingOrders'] as int),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Recent orders
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('সাম্প্রতিক অর্ডার',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AdminColors.textPrimary)),
                TextButton(
                  onPressed: () => context.go(AdminRoutes.orders),
                  child: const Text('সব দেখুন',
                      style:
                          TextStyle(color: AdminColors.primary, fontSize: 13)),
                ),
              ],
            ),
            const SizedBox(height: 12),

            recentOrdersAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => const SizedBox(),
              data: (orders) => Container(
                decoration: BoxDecoration(
                  color: AdminColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AdminColors.divider),
                ),
                child: orders.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(
                            child: Text('কোনো অর্ডার নেই',
                                style: TextStyle(
                                    color: AdminColors.textSecondary))),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: orders.length,
                        separatorBuilder: (_, __) => const Divider(
                            color: AdminColors.divider, height: 1),
                        itemBuilder: (_, i) {
                          final o = orders[i];
                          final customerName =
                              o['profiles']?['full_name'] as String? ??
                                  'অজানা';
                          final status = o['order_status'] as String;
                          final total =
                              (o['total_amount'] as num).toDouble();
                          return ListTile(
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                  color: AdminColors.primary
                                      .withValues(alpha: 0.12),
                                  shape: BoxShape.circle),
                              child: Center(
                                  child: Text(
                                      customerName.isNotEmpty
                                          ? customerName[0].toUpperCase()
                                          : 'অ',
                                      style: const TextStyle(
                                          color: AdminColors.primary,
                                          fontWeight: FontWeight.w700))),
                            ),
                            title: Text(customerName,
                                style: const TextStyle(
                                    color: AdminColors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14)),
                            subtitle: Text(
                                '${AdminConstants.currencySymbol}${total.toStringAsFixed(0)}',
                                style: const TextStyle(
                                    color: AdminColors.primary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600)),
                            trailing: _StatusChip(status: status),
                          );
                        },
                      ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  String _todayDate() {
    final now = DateTime.now();
    const months = [
      'জানুয়ারি',
      'ফেব্রুয়ারি',
      'মার্চ',
      'এপ্রিল',
      'মে',
      'জুন',
      'জুলাই',
      'আগস্ট',
      'সেপ্টেম্বর',
      'অক্টোবর',
      'নভেম্বর',
      'ডিসেম্বর'
    ];
    return '${now.day} ${months[now.month - 1]}, ${now.year}';
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color bgColor;
  final VoidCallback? onTap;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.bgColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: AdminColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AdminColors.divider)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                  color: bgColor, borderRadius: BorderRadius.circular(14)),
              child: Icon(icon, color: color, size: 24)),
          const SizedBox(height: 16),
          Text(value,
              style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AdminColors.textPrimary)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(
                  fontSize: 12, color: AdminColors.textSecondary)),
        ]),
      ),
    );
  }
}

class _RevenueCard extends StatelessWidget {
  final double revenue;
  final int pending;

  const _RevenueCard({required this.revenue, required this.pending});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          gradient: AdminColors.primaryGradient,
          borderRadius: BorderRadius.circular(16)),
      child: Row(children: [
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('মোট রাজস্ব আয়',
              style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 6),
          Text('${AdminConstants.currencySymbol}${revenue.toStringAsFixed(0)}',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20)),
            child: Text('$pending টি অর্ডার অপেক্ষমান',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600)),
          ),
        ])),
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle),
          child: const Icon(Icons.account_balance_wallet_rounded,
              color: Colors.white, size: 28),
        ),
      ]),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    String text;

    switch (status) {
      case 'delivered':
        bg = AdminColors.successBg;
        fg = AdminColors.success;
        text = 'ডেলিভারি সম্পন্ন';
        break;
      case 'processing':
        bg = AdminColors.infoBg;
        fg = AdminColors.info;
        text = 'প্রক্রিয়াধীন';
        break;
      case 'shipped':
        bg = AdminColors.primary.withValues(alpha: 0.12);
        fg = AdminColors.primary;
        text = 'পাঠানো হয়েছে';
        break;
      case 'cancelled':
        bg = AdminColors.errorBg;
        fg = AdminColors.error;
        text = 'বাতিল';
        break;
      default:
        bg = AdminColors.warning.withValues(alpha: 0.12);
        fg = AdminColors.warning;
        text = 'অপেক্ষমান';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Text(text,
          style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }
}
