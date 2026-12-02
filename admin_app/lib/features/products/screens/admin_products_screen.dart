import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/admin_constants.dart';
import '../../../core/theme/admin_theme.dart';
import '../../auth/providers/admin_auth_provider.dart';

final adminProductsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final client = ref.watch(adminSupabaseClientProvider);
  final res = await client.from('products').select('*, profiles(full_name), categories(name)').order('created_at', ascending: false);
  return (res as List).map((e) => e as Map<String, dynamic>).toList();
});

class AdminProductsScreen extends ConsumerWidget {
  const AdminProductsScreen({super.key});
  @override Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(adminProductsProvider);
    return Scaffold(
      backgroundColor: AdminColors.background,
      appBar: AppBar(
        backgroundColor: AdminColors.surface,
        elevation: 0,
        title: const Text('পণ্য নিয়ন্ত্রণ', style: TextStyle(color: AdminColors.textPrimary, fontWeight: FontWeight.w700)),
      ),
      body: productsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString(), style: const TextStyle(color: AdminColors.error))),
        data: (products) => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: products.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (_, i) {
            final p = products[i];
            final active = p['is_active'] as bool? ?? true;
            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AdminColors.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: AdminColors.divider)),
              child: Row(children: [
                Container(width: 56, height: 56, decoration: BoxDecoration(color: AdminColors.surfaceVariant, borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.inventory_2_outlined, color: AdminColors.textSecondary)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p['title'] as String? ?? '', style: const TextStyle(color: AdminColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 14), maxLines: 2, overflow: TextOverflow.ellipsis),
                  Text('${p['profiles']?['full_name'] ?? 'বিক্রেতা'} • ${AdminConstants.currencySymbol}${p['price']} • স্টক: ${p['stock'] ?? 0}',
                      style: const TextStyle(color: AdminColors.textSecondary, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: active ? AdminColors.successBg : AdminColors.errorBg, borderRadius: BorderRadius.circular(20)),
                      child: Text(active ? 'সক্রিয়' : 'নিষ্ক্রিয়', style: TextStyle(fontSize: 11, color: active ? AdminColors.success : AdminColors.error, fontWeight: FontWeight.w600))),
                ])),
                Switch(value: active, activeThumbColor: AdminColors.success,
                    onChanged: (v) async {
                      final client = ref.read(adminSupabaseClientProvider);
                      await client.from('products').update({'is_active': v}).eq('id', p['id']);
                      ref.invalidate(adminProductsProvider);
                    }),
              ]),
            );
          },
        ),
      ),
    );
  }
}
