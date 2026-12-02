import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/admin_theme.dart';
import '../../auth/providers/admin_auth_provider.dart';

final allSellersProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final client = ref.watch(adminSupabaseClientProvider);
  final res = await client
      .from('profiles')
      .select()
      .order('created_at', ascending: false);

  final list = (res as List).map((e) => e as Map<String, dynamic>).toList();
  return list.where((p) {
    final role = (p['role'] as String? ?? '').toLowerCase();
    final shopName = (p['shop_name'] as String? ?? '').trim();
    final isVerified = p['is_verified_seller'] == true;
    if (role == 'admin') return false;
    return role == 'seller' || isVerified || shopName.isNotEmpty;
  }).toList();
});

class SellersScreen extends ConsumerWidget {
  const SellersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sellersAsync = ref.watch(allSellersProvider);
    final sellersList = sellersAsync.valueOrNull ?? [];
    final pendingCount =
        sellersList.where((s) => s['is_verified_seller'] != true).length;
    final verifiedCount =
        sellersList.where((s) => s['is_verified_seller'] == true).length;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AdminColors.background,
        appBar: AppBar(
          backgroundColor: AdminColors.surface,
          elevation: 0,
          title: const Text(
            'বিক্রেতা ও আবেদন ব্যবস্থাপনা',
            style: TextStyle(
              color: AdminColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded,
                  color: AdminColors.textSecondary),
              onPressed: () => ref.invalidate(allSellersProvider),
            ),
          ],
          bottom: TabBar(
            labelColor: AdminColors.primary,
            unselectedLabelColor: AdminColors.textSecondary,
            indicatorColor: AdminColors.primary,
            tabs: [
              Tab(
                text: sellersAsync.hasValue
                    ? 'অপেক্ষমান আবেদন ($pendingCount)'
                    : 'অপেক্ষমান আবেদন',
              ),
              Tab(
                text: sellersAsync.hasValue
                    ? 'ভেরিফাইড বিক্রেতা ($verifiedCount)'
                    : 'ভেরিফাইড বিক্রেতা',
              ),
            ],
          ),
        ),
        body: sellersAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline,
                    color: AdminColors.error, size: 48),
                const SizedBox(height: 12),
                const Text(
                  'ডেটা লোড করতে সমস্যা হয়েছে',
                  style: TextStyle(
                      color: AdminColors.error, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Text(
                  e.toString(),
                  style: const TextStyle(
                      color: AdminColors.textSecondary, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => ref.invalidate(allSellersProvider),
                  child: const Text('পুনরায় চেষ্টা করুন'),
                ),
              ],
            ),
          ),
          data: (sellers) {
            final pending =
                sellers.where((s) => s['is_verified_seller'] != true).toList();
            final verified =
                sellers.where((s) => s['is_verified_seller'] == true).toList();
            return TabBarView(
              children: [
                _SellerList(
                  sellers: pending,
                  emptyMessage: 'কোনো অপেক্ষমান আবেদন নেই।',
                  ref: ref,
                  isPendingTab: true,
                ),
                _SellerList(
                  sellers: verified,
                  emptyMessage: 'কোনো ভেরিফাইড বিক্রেতা নেই।',
                  ref: ref,
                  isPendingTab: false,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SellerList extends StatelessWidget {
  final List<Map<String, dynamic>> sellers;
  final String emptyMessage;
  final WidgetRef ref;
  final bool isPendingTab;

  const _SellerList({
    required this.sellers,
    required this.emptyMessage,
    required this.ref,
    required this.isPendingTab,
  });

  @override
  Widget build(BuildContext context) {
    if (sellers.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => ref.refresh(allSellersProvider.future),
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isPendingTab
                          ? Icons.hourglass_empty_rounded
                          : Icons.store_outlined,
                      size: 56,
                      color: AdminColors.textSecondary.withValues(alpha: 0.4),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      emptyMessage,
                      style: const TextStyle(
                          color: AdminColors.textSecondary, fontSize: 15),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.refresh(allSellersProvider.future),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: sellers.length,
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemBuilder: (_, i) {
          final s = sellers[i];
          final name = (s['full_name'] as String? ?? 'ব্যবহারকারী').trim();
          final shopName = (s['shop_name'] as String? ?? '').trim();
          final phone = (s['phone'] as String? ?? '').trim();
          final email = (s['email'] as String? ?? '').trim();
          final verified = s['is_verified_seller'] as bool? ?? false;

          final displayTitle =
              shopName.isNotEmpty ? shopName : (name.isNotEmpty ? name : 'দোকানের নাম নেই');

          return Container(
            decoration: BoxDecoration(
              color: AdminColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: verified
                    ? AdminColors.divider
                    : AdminColors.warning.withValues(alpha: 0.5),
                width: verified ? 1 : 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Row with Avatar and Badge
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: verified
                              ? AdminColors.successBg
                              : AdminColors.warning.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            displayTitle.isNotEmpty
                                ? displayTitle[0].toUpperCase()
                                : 'S',
                            style: TextStyle(
                              color: verified
                                  ? AdminColors.success
                                  : AdminColors.warning,
                              fontWeight: FontWeight.w700,
                              fontSize: 20,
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
                              displayTitle,
                              style: const TextStyle(
                                color: AdminColors.textPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'আবেদনকারী: $name',
                              style: const TextStyle(
                                color: AdminColors.textSecondary,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: verified
                              ? AdminColors.successBg
                              : AdminColors.warning.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: verified
                                ? AdminColors.success.withValues(alpha: 0.3)
                                : AdminColors.warning.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              verified
                                  ? Icons.verified_rounded
                                  : Icons.hourglass_top_rounded,
                              size: 13,
                              color: verified
                                  ? AdminColors.success
                                  : AdminColors.warning,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              verified ? 'ভেরিফাইড' : 'অপেক্ষমান',
                              style: TextStyle(
                                fontSize: 11,
                                color: verified
                                    ? AdminColors.success
                                    : AdminColors.warning,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),
                  const Divider(height: 1, color: AdminColors.divider),
                  const SizedBox(height: 12),

                  // Details rows
                  if (phone.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          const Icon(Icons.phone_outlined,
                              size: 16, color: AdminColors.textSecondary),
                          const SizedBox(width: 8),
                          Text(
                            phone,
                            style: const TextStyle(
                              color: AdminColors.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (email.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          const Icon(Icons.email_outlined,
                              size: 16, color: AdminColors.textSecondary),
                          const SizedBox(width: 8),
                          Text(
                            email,
                            style: const TextStyle(
                              color: AdminColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 14),

                  // Action Buttons
                  if (!verified) ...[
                    Row(
                      children: [
                        // Reject / Cancel button
                        Expanded(
                          flex: 2,
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              try {
                                final client =
                                    ref.read(adminSupabaseClientProvider);
                                await client.from('profiles').update({
                                  'role': 'customer',
                                  'shop_name': '',
                                  'is_verified_seller': false,
                                  'updated_at':
                                      DateTime.now().toIso8601String(),
                                }).eq('id', s['id']);
                                ref.invalidate(allSellersProvider);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                          'বিক্রেতা আবেদনটি বাতিল করা হয়েছে'),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }
                              } catch (e) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      backgroundColor: AdminColors.error,
                                      content: Text('বাতিল করতে ব্যর্থ: $e'),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }
                              }
                            },
                            icon: const Icon(Icons.close_rounded,
                                size: 16, color: AdminColors.error),
                            label: const Text(
                              'বাতিল করুন',
                              style: TextStyle(
                                color: AdminColors.error,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                  color: AdminColors.error),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Accept / Approve Button
                        Expanded(
                          flex: 3,
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              try {
                                final client =
                                    ref.read(adminSupabaseClientProvider);
                                await client.from('profiles').update({
                                  'is_verified_seller': true,
                                  'role': 'seller',
                                  'updated_at':
                                      DateTime.now().toIso8601String(),
                                }).eq('id', s['id']);
                                ref.invalidate(allSellersProvider);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      backgroundColor: AdminColors.success,
                                      content: Text(
                                        'বিক্রেতা আবেদন সফলভাবে গ্রহণ ও অনুমোদন করা হয়েছে',
                                      ),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }
                              } catch (e) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      backgroundColor: AdminColors.error,
                                      content:
                                          Text('অনুমোদন করতে ব্যর্থ: $e'),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }
                              }
                            },
                            icon: const Icon(Icons.check_circle_outline_rounded,
                                size: 18, color: Colors.white),
                            label: const Text(
                              'আবেদন গ্রহণ করুন',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AdminColors.success,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () async {
                          try {
                            final client =
                                ref.read(adminSupabaseClientProvider);
                            await client.from('profiles').update({
                              'is_verified_seller': false,
                              'role': 'customer',
                              'updated_at':
                                  DateTime.now().toIso8601String(),
                            }).eq('id', s['id']);
                            ref.invalidate(allSellersProvider);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('বিক্রেতা স্থগিত করা হয়েছে'),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  backgroundColor: AdminColors.error,
                                  content: Text('স্থগিত করতে ব্যর্থ: $e'),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            }
                          }
                        },
                        icon: const Icon(Icons.block_rounded,
                            size: 16, color: AdminColors.error),
                        label: const Text(
                          'স্থগিত করুন',
                          style: TextStyle(
                              color: AdminColors.error,
                              fontSize: 13,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
