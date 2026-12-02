import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../models/order_model.dart';
import '../screens/orders_screen.dart';
import '../../../auth/providers/auth_provider.dart';

final orderDetailProvider =
    FutureProvider.family<OrderModel?, String>((ref, id) async {
  final ordersList = ref.watch(ordersProvider).valueOrNull ?? [];
  final foundLocal = ordersList.where((o) => o.id == id).firstOrNull;
  if (foundLocal != null) return foundLocal;

  final client = ref.watch(supabaseClientProvider);
  try {
    final res = await client
        .from('orders')
        .select('*, order_items(*, products(title, images))')
        .eq('id', id)
        .single();
    return OrderModel.fromJson(res);
  } catch (e) {
    throw Exception('অর্ডার লোড করতে ব্যর্থ।');
  }
});

class OrderDetailScreen extends ConsumerWidget {
  final String orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final orderAsync = ref.watch(orderDetailProvider(orderId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('অর্ডার বিবরণ'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: orderAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => BazarioErrorWidget(
          message: e.toString(),
          onRetry: () => ref.invalidate(orderDetailProvider(orderId)),
        ),
        data: (order) {
          if (order == null) {
            return const BazarioErrorWidget(message: 'অর্ডার পাওয়া যায়নি।');
          }

          final isPending = order.orderStatus == AppConstants.statusPending;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Order header card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.cardDark : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark
                          ? AppColors.dividerDark
                          : AppColors.dividerLight,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'অর্ডার #${order.id.length >= 8 ? order.id.substring(0, 8) : order.id}',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: isDark
                                  ? AppColors.textPrimaryDark
                                  : AppColors.textPrimaryLight,
                            ),
                          ),
                          StatusBadge(status: order.orderStatus),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _DetailRow(
                        label: 'ডেলিভারি ঠিকানা',
                        value: order.shippingAddress,
                      ),
                      const SizedBox(height: 8),
                      _DetailRow(label: 'মোবাইল', value: order.phone),
                      const SizedBox(height: 8),
                      _DetailRow(
                        label: 'পেমেন্ট পদ্ধতি',
                        value: order.paymentMethod == 'cash_on_delivery'
                            ? 'ক্যাশ অন ডেলিভারি'
                            : order.paymentMethod == 'sslcommerz'
                                ? 'SSLCommerz (Sandbox)'
                                : order.paymentMethod.toUpperCase(),
                      ),
                      const SizedBox(height: 8),
                      _DetailRow(
                        label: 'সর্বমোট',
                        value:
                            '${AppConstants.currencySymbol}${order.totalAmount.toStringAsFixed(0)}',
                        bold: true,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Order Tracking Stepper
                _OrderTrackingStepper(status: order.orderStatus, isDark: isDark),

                const SizedBox(height: 16),

                // Order items
                Text(
                  'অর্ডার আইটেম',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                ),
                const SizedBox(height: 12),
                ...order.items.map(
                  (item) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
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
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: SizedBox(
                            width: 54,
                            height: 54,
                            child: item.productImage != null &&
                                    item.productImage!.isNotEmpty
                                ? CachedNetworkImage(
                                    imageUrl: item.productImage!,
                                    fit: BoxFit.cover,
                                    errorWidget: (_, __, ___) => Container(
                                      color: AppColors.backgroundLight,
                                      child: const Icon(
                                        Icons.inventory_2_outlined,
                                        size: 20,
                                        color: AppColors.textHintLight,
                                      ),
                                    ),
                                  )
                                : Container(
                                    color: AppColors.backgroundLight,
                                    child: const Icon(
                                      Icons.inventory_2_outlined,
                                      size: 20,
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
                                item.productTitle ?? 'পণ্য',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? AppColors.textPrimaryDark
                                      : AppColors.textPrimaryLight,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'পরিমাণ: ${item.quantity} × ${AppConstants.currencySymbol}${item.price.toStringAsFixed(0)}',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isDark
                                      ? AppColors.textSecondaryDark
                                      : AppColors.textSecondaryLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${AppConstants.currencySymbol}${item.totalPrice.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Cancel Order Button (only when pending)
                if (isPending)
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.cancel_outlined,
                          color: AppColors.error),
                      label: const Text(
                        'অর্ডার বাতিল করুন',
                        style: TextStyle(
                          color: AppColors.error,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.error),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (dCtx) => AlertDialog(
                            title: const Text('অর্ডার বাতিল'),
                            content: const Text(
                              'আপনি কি নিশ্চিতভাবে এই অর্ডারটি বাতিল করতে চান?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(dCtx, false),
                                child: const Text('না'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(dCtx, true),
                                child: const Text(
                                  'হ্যাঁ, বাতিল করুন',
                                  style: TextStyle(color: AppColors.error),
                                ),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true) {
                          try {
                            final client = ref.read(supabaseClientProvider);
                            await client.from('orders').update({
                              'order_status': AppConstants.statusCancelled,
                            }).eq('id', order.id);
                            await client.from('order_items').update({
                              'item_status': AppConstants.statusCancelled,
                            }).eq('order_id', order.id);

                            ref.invalidate(orderDetailProvider(orderId));
                            ref.invalidate(ordersProvider);

                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('অর্ডার সফলভাবে বাতিল করা হয়েছে।'),
                                  behavior: SnackBarBehavior.floating,
                                  backgroundColor: AppColors.error,
                                ),
                              );
                            }
                          } catch (e) {
                              debugPrint('Order cancellation error: $e');
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('অর্ডার বাতিল করা সম্ভব হয়নি। অনুগ্রহ করে আবার চেষ্টা করুন।'),
                                    behavior: SnackBarBehavior.floating,
                                    backgroundColor: AppColors.error,
                                  ),
                                );
                              }
                            }
                          }
                        },
                    ),
                  ),

                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _OrderTrackingStepper extends StatelessWidget {
  final String status;
  final bool isDark;

  const _OrderTrackingStepper({required this.status, required this.isDark});

  @override
  Widget build(BuildContext context) {
    if (status == AppConstants.statusCancelled) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
        ),
        child: const Row(
          children: [
            Icon(Icons.cancel_rounded, color: AppColors.error, size: 22),
            SizedBox(width: 10),
            Text(
              'এই অর্ডারটি বাতিল করা হয়েছে।',
              style: TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ],
        ),
      );
    }

    final steps = ['অর্ডার গৃহীত', 'প্রক্রিয়াধীন', 'ডেলিভারিতে', 'সম্পন্ন'];
    int currentStep = 0;
    if (status == AppConstants.statusPending) currentStep = 0;
    if (status == AppConstants.statusProcessing) currentStep = 1;
    if (status == AppConstants.statusShipped) currentStep = 2;
    if (status == AppConstants.statusDelivered) currentStep = 3;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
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
          Text(
            'অর্ডার ট্র্যাকিং',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(steps.length, (i) {
              final isDone = i <= currentStep;
              return Expanded(
                child: Column(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: isDone
                            ? AppColors.primary
                            : (isDark ? Colors.white12 : Colors.grey.shade300),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isDone ? Icons.check_rounded : Icons.circle,
                        size: isDone ? 16 : 8,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      steps[i],
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: isDone ? FontWeight.w700 : FontWeight.w500,
                        color: isDone
                            ? (isDark ? Colors.white : Colors.black87)
                            : (isDark ? Colors.white38 : Colors.grey),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  const _DetailRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              color: bold
                  ? AppColors.primary
                  : (isDark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimaryLight),
            ),
          ),
        ),
      ],
    );
  }
}
