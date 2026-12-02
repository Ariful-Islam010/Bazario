import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/admin_constants.dart';
import '../../../core/theme/admin_theme.dart';
import '../../auth/providers/admin_auth_provider.dart';

final adminAllOrdersProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final client = ref.watch(adminSupabaseClientProvider);
  final res = await client.from('orders').select('*, profiles(full_name, email)').order('created_at', ascending: false);
  return (res as List).map((e) => e as Map<String, dynamic>).toList();
});

class AdminOrdersScreen extends ConsumerWidget {
  const AdminOrdersScreen({super.key});
  @override Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(adminAllOrdersProvider);
    return Scaffold(
      backgroundColor: AdminColors.background,
      appBar: AppBar(
        backgroundColor: AdminColors.surface,
        elevation: 0,
        title: const Text('অর্ডার নিয়ন্ত্রণ', style: TextStyle(color: AdminColors.textPrimary, fontWeight: FontWeight.w700)),
      ),
      body: ordersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString(), style: const TextStyle(color: AdminColors.error))),
        data: (orders) => orders.isEmpty
            ? const Center(child: Text('কোনো অর্ডার নেই।', style: TextStyle(color: AdminColors.textSecondary)))
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: orders.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final o = orders[i];
                  final customerName = o['profiles']?['full_name'] as String? ?? 'অজানা';
                  final status = o['order_status'] as String? ?? 'pending';
                  final total = (o['total_amount'] as num).toDouble();
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: AdminColors.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: AdminColors.divider)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(child: Text('অর্ডার #${o['id'] != null ? o['id'].toString().substring(0, 8) : ''}', style: const TextStyle(color: AdminColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 13))),
                        _OStatusBadge(status: status),
                      ]),
                      const SizedBox(height: 6),
                      Text('$customerName • ৳${total.toStringAsFixed(0)}', style: const TextStyle(color: AdminColors.textSecondary, fontSize: 13)),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        initialValue: status,
                        isDense: true,
                        dropdownColor: AdminColors.surface,
                        style: const TextStyle(color: AdminColors.textPrimary, fontSize: 13),
                        decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8), isDense: true),
                        items: AdminConstants.orderStatuses.map((s) => DropdownMenuItem(value: s, child: Text(AdminConstants.statusLabel(s)))).toList(),
                        onChanged: (v) async {
                          if (v != null) {
                            final client = ref.read(adminSupabaseClientProvider);
                            await client.from('orders').update({'order_status': v}).eq('id', o['id']);
                            ref.invalidate(adminAllOrdersProvider);
                          }
                        },
                      ),
                    ]),
                  );
                },
              ),
      ),
    );
  }
}
class _OStatusBadge extends StatelessWidget {
  final String status;
  const _OStatusBadge({required this.status});
  @override Widget build(BuildContext context) {
    final (label, color, bg) = _style(status);
    return Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w700)));
  }
  (String, Color, Color) _style(String s) {
    switch (s) {
      case 'pending': return ('অপেক্ষমান', AdminColors.warning, AdminColors.warningBg);
      case 'processing': return ('প্রক্রিয়াধীন', AdminColors.info, AdminColors.infoBg);
      case 'shipped': return ('পাঠানো হয়েছে', AdminColors.primary, AdminColors.primary.withValues(alpha: 0.15));
      case 'delivered': return ('ডেলিভারি', AdminColors.success, AdminColors.successBg);
      default: return ('বাতিল', AdminColors.error, AdminColors.errorBg);
    }
  }
}
