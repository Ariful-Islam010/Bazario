import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../models/order_model.dart';
import '../../../auth/providers/auth_provider.dart';

final ordersProvider =
    StateNotifierProvider<OrdersNotifier, AsyncValue<List<OrderModel>>>((ref) {
  return OrdersNotifier(ref);
});

class OrdersNotifier extends StateNotifier<AsyncValue<List<OrderModel>>> {
  final Ref _ref;
  final List<OrderModel> _localOrders = [];

  OrdersNotifier(this._ref) : super(const AsyncValue.loading()) {
    _initOrders();
  }

  Future<void> _initOrders() async {
    await _loadFromLocalCache();
    await fetchOrders();
  }

  Future<void> _loadFromLocalCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedJson = prefs.getString('cached_orders_list');
      if (cachedJson != null && cachedJson.isNotEmpty) {
        final list = (jsonDecode(cachedJson) as List)
            .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
            .toList();
        if (list.isNotEmpty && state.valueOrNull == null) {
          state = AsyncValue.data(list);
        }
      }
    } catch (e) {
      debugPrint('Error loading cached orders: $e');
    }
  }

  Future<void> _saveToLocalCache(List<OrderModel> orders) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = jsonEncode(orders.map((o) => o.toJson()).toList());
      await prefs.setString('cached_orders_list', jsonStr);
    } catch (e) {
      debugPrint('Error saving cached orders: $e');
    }
  }

  Future<void> fetchOrders() async {
    final client = _ref.read(supabaseClientProvider);
    final user = _ref.read(currentUserProvider);

    List<OrderModel> remoteOrders = [];
    if (user != null) {
      try {
        final response = await client
            .from('orders')
            .select('*, order_items(*, products(title, images))')
            .eq('user_id', user.id)
            .order('created_at', ascending: false);
        remoteOrders = (response as List)
            .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (e) {
        debugPrint('Orders fetch from Supabase note: $e');
      }
    }

    // Merge remote orders with local orders without duplicates
    final seenIds = <String>{};
    final merged = <OrderModel>[];
    for (final o in [..._localOrders, ...remoteOrders]) {
      if (seenIds.add(o.id)) {
        merged.add(o);
      }
    }

    if (merged.isNotEmpty) {
      state = AsyncValue.data(merged);
      _saveToLocalCache(merged);
    } else {
      final existing = state.valueOrNull ?? [];
      state = AsyncValue.data(existing);
    }
  }

  void addOrder(OrderModel newOrder) {
    _localOrders.insert(0, newOrder);
    final current = state.valueOrNull ?? [];
    final updated = [newOrder, ...current.where((o) => o.id != newOrder.id)];
    state = AsyncValue.data(updated);
    _saveToLocalCache(updated);
  }

  void cancelOrder(String orderId) {
    _localOrders.removeWhere((o) => o.id == orderId);
    final current = state.valueOrNull ?? [];
    final updated = current.map((o) {
      if (o.id == orderId) {
        return OrderModel(
          id: o.id,
          userId: o.userId,
          customerName: o.customerName,
          totalAmount: o.totalAmount,
          subtotal: o.subtotal,
          deliveryFee: o.deliveryFee,
          shippingAddress: o.shippingAddress,
          phone: o.phone,
          paymentMethod: o.paymentMethod,
          paymentStatus: o.paymentStatus,
          orderStatus: 'cancelled',
          items: o.items,
          createdAt: o.createdAt,
        );
      }
      return o;
    }).toList();
    state = AsyncValue.data(updated);
    _saveToLocalCache(updated);

    try {
      _ref
          .read(supabaseClientProvider)
          .from('orders')
          .update({'order_status': 'cancelled'})
          .eq('id', orderId);
    } catch (e) {
      debugPrint('Orders cancel supabase error: $e');
    }
  }
}

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(ordersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('আমার অর্ডার')),
      body: ordersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => BazarioErrorWidget(
          message: error.toString(),
          onRetry: () => ref.read(ordersProvider.notifier).fetchOrders(),
        ),
        data: (orders) {
          if (orders.isEmpty) {
            return BazarioEmptyWidget(
              title: 'কোনো অর্ডার নেই',
              subtitle: 'এখনো কোনো অর্ডার দেওয়া হয়নি। কেনাকাটা শুরু করুন!',
              icon: Icons.receipt_long_outlined,
              actionLabel: 'কেনাকাটা করুন',
              onAction: () => context.go(AppRoutes.home),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) => _OrderTile(order: orders[i]),
          );
        },
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  final OrderModel order;
  const _OrderTile({required this.order});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () => context.push('/order/${order.id}'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'অর্ডার #${order.id.length >= 8 ? order.id.substring(0, 8).toUpperCase() : order.id.toUpperCase()}',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                    ),
                  ),
                ),
                StatusBadge(status: order.orderStatus),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${order.items.length}টি পণ্য • ${AppConstants.currencySymbol}${order.totalAmount.toStringAsFixed(0)}',
              style: TextStyle(
                fontSize: 13,
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _formatDate(order.createdAt),
              style: TextStyle(
                fontSize: 12,
                color: isDark ? AppColors.textHintDark : AppColors.textHintLight,
              ),
            ),
            if (order.items.isNotEmpty) ...[
              const SizedBox(height: 10),
              const Divider(height: 1),
              const SizedBox(height: 10),
              ...order.items.take(2).map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.circle,
                        size: 6,
                        color: AppColors.textHintLight,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${item.productTitle ?? 'পণ্য'} × ${item.quantity}',
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (order.items.length > 2)
                Text(
                  'এবং ${order.items.length - 2}টি আরো পণ্য',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.primary,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'জানুয়ারি', 'ফেব্রুয়ারি', 'মার্চ', 'এপ্রিল', 'মে', 'জুন',
      'জুলাই', 'আগস্ট', 'সেপ্টেম্বর', 'অক্টোবর', 'নভেম্বর', 'ডিসেম্বর'
    ];
    return '${date.day} ${months[date.month - 1]}, ${date.year}';
  }
}
