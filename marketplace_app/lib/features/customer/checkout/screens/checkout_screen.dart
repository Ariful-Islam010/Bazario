import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/validators/form_validators.dart';
import '../../../../shared/widgets/bazario_text_field.dart';
import '../../../../shared/widgets/bazario_button.dart';
import '../../cart/providers/cart_provider.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../profile/screens/address_screen.dart';
import '../../orders/models/order_model.dart' hide AddressModel;
import '../../orders/screens/orders_screen.dart';
import '../widgets/bangladeshi_payment_sheet.dart';
import '../widgets/sslcommerz_payment_sheet.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _areaCtrl = TextEditingController();
  final _cityCtrl = TextEditingController(text: 'ঢাকা');
  final _couponCtrl = TextEditingController();

  String _paymentMethod = 'cash_on_delivery';
  bool _isPlacingOrder = false;
  bool _couponApplied = false;
  double _discountAmount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final addresses = ref.read(userAddressesProvider).valueOrNull ?? [];
      final defaultAddr = addresses.where((a) => a.isDefault).firstOrNull ?? addresses.firstOrNull;
      if (defaultAddr != null && mounted) {
        setState(() {
          _nameCtrl.text = defaultAddr.fullName;
          _phoneCtrl.text = defaultAddr.phone;
          _addressCtrl.text = defaultAddr.addressLine;
          _areaCtrl.text = defaultAddr.area;
          _cityCtrl.text = defaultAddr.city;
        });
      } else {
        final user = ref.read(currentUserProvider);
        if (user != null && mounted) {
          setState(() {
            final metadataName = user.userMetadata?['full_name'] as String?;
            _nameCtrl.text = metadataName ?? user.email?.split('@').first ?? '';
            _phoneCtrl.text = user.phone ?? '';
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _areaCtrl.dispose();
    _cityCtrl.dispose();
    _couponCtrl.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (_isPlacingOrder) return; // Idempotency guard: prevent double-clicks
    if (!_formKey.currentState!.validate()) return;

    // 1. Mandatory authentication check
    final user = ref.read(currentUserProvider);
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('অর্ডার সম্পন্ন করতে অনুগ্রহ করে আগে লগইন করুন।'),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'লগইন',
            textColor: Colors.white,
            onPressed: () => context.push(AppRoutes.login),
          ),
        ),
      );
      context.push(AppRoutes.login);
      return;
    }

    final cartItems = ref.read(cartProvider).valueOrNull ?? [];
    if (cartItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('আপনার কার্ট খালি। অর্ডার করতে অনুগ্রহ করে পণ্য যোগ করুন।'),
          backgroundColor: AppColors.warning,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isPlacingOrder = true);

    try {
      final userId = user.id;
      final cartTotal = ref.read(cartTotalProvider);
      final orderId = const Uuid().v4();
      const deliveryFee = 60.0;
      final finalTotal = (cartTotal - _discountAmount + deliveryFee) > 0
          ? (cartTotal - _discountAmount + deliveryFee)
          : 0.0;
      final couponCode = _couponApplied ? _couponCtrl.text.trim().toUpperCase() : '';

      String paymentStatus = 'pending';
      String? transactionId;

      // Online Bangladeshi Payment Gateway Simulation (SSLCommerz / bKash / Nagad / Rocket)
      if (_paymentMethod != 'cash_on_delivery') {
        final PaymentResult? paymentResult;
        if (_paymentMethod == 'sslcommerz') {
          paymentResult = await SslcommerzPaymentSheet.show(
            context: context,
            amount: finalTotal,
          );
        } else {
          paymentResult = await BangladeshiPaymentSheet.show(
            context: context,
            method: _paymentMethod,
            amount: finalTotal,
          );
        }

        if (paymentResult == null || !paymentResult.isSuccess) {
          if (mounted) {
            setState(() => _isPlacingOrder = false);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('পেমেন্ট বাতিল করা হয়েছে।'),
                backgroundColor: AppColors.warning,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
          return;
        }

        paymentStatus = 'paid';
        transactionId = paymentResult.transactionId;
      }
      
      // 2. Input sanitization to prevent script injection / XSS
      final rawAddress =
          '${_addressCtrl.text.trim()}, ${_areaCtrl.text.trim()}, ${_cityCtrl.text.trim()}';
      final address = FormValidators.sanitizeText(rawAddress);
      final customerName = FormValidators.sanitizeText(_nameCtrl.text.trim());
      final phone = FormValidators.sanitizeText(_phoneCtrl.text.trim());

      // 3. Database placement (try atomic stored procedure first, fallback to batch)
      try {
        final client = ref.read(supabaseClientProvider);
        final itemsPayload = cartItems.map((item) => {
          'product_id': item.productId,
          'seller_id': item.product?.sellerId ?? '',
          'product_title': item.product?.title ?? '',
          'product_image': item.product?.images.isNotEmpty == true ? item.product!.images.first : '',
          'quantity': item.quantity,
          'price': item.product?.effectivePrice ?? item.product?.price ?? 0,
        }).toList();

        await client.rpc('place_order_atomic', params: {
          'p_user_id': userId,
          'p_customer_name': customerName,
          'p_phone': phone,
          'p_shipping_address': address,
          'p_payment_method': _paymentMethod,
          'p_subtotal': cartTotal,
          'p_delivery_fee': deliveryFee,
          'p_total_amount': finalTotal,
          'p_items': itemsPayload,
          'p_idempotency_key': orderId,
          'p_coupon_code': couponCode,
          'p_discount_amount': _discountAmount,
          'p_payment_status': paymentStatus,
          'p_transaction_id': transactionId ?? '',
        });
      } catch (atomicErr) {
        debugPrint('Atomic RPC note (falling back to standard insert): $atomicErr');
        final client = ref.read(supabaseClientProvider);
        await client.from('orders').insert({
          'id': orderId,
          'user_id': userId,
          'customer_name': customerName,
          'subtotal': cartTotal,
          'delivery_fee': deliveryFee,
          'total_amount': finalTotal,
          'shipping_address': address,
          'phone': phone,
          'payment_method': _paymentMethod,
          'payment_status': paymentStatus,
          'transaction_id': transactionId ?? '',
          'order_status': AppConstants.statusPending,
          'idempotency_key': orderId,
          'coupon_code': couponCode,
          'discount_amount': _discountAmount,
        });

        final orderItems = cartItems.map((item) => {
          'order_id': orderId,
          'product_id': item.productId,
          'seller_id': item.product?.sellerId ?? '',
          'product_title': item.product?.title ?? '',
          'product_image': item.product?.images.isNotEmpty == true ? item.product!.images.first : '',
          'quantity': item.quantity,
          'price_at_purchase': item.product?.effectivePrice ?? item.product?.price ?? 0,
          'item_status': AppConstants.statusPending,
        }).toList();

        await client.from('order_items').insert(orderItems);

        // Update product stock in database
        for (final item in cartItems) {
          try {
            final pRes = await client
                .from('products')
                .select('stock')
                .eq('id', item.productId)
                .maybeSingle();
            if (pRes != null && pRes['stock'] != null) {
              final currentStock = (pRes['stock'] as num).toInt();
              final newStock = (currentStock - item.quantity).clamp(0, 999999);
              await client
                  .from('products')
                  .update({'stock': newStock})
                  .eq('id', item.productId);
            }
          } catch (e) {
            debugPrint('Stock update note for ${item.productId}: $e');
          }
        }
      }

      // Clear cart
      await ref.read(cartProvider.notifier).clearCart();

      // Register immediately in orders provider so Orders tab displays it instantly
      final newOrderModel = OrderModel(
        id: orderId,
        userId: userId,
        customerName: _nameCtrl.text.trim(),
        totalAmount: finalTotal,
        subtotal: cartTotal,
        deliveryFee: deliveryFee,
        shippingAddress: address,
        phone: _phoneCtrl.text.trim(),
        paymentMethod: _paymentMethod,
        paymentStatus: paymentStatus,
        orderStatus: AppConstants.statusPending,
        createdAt: DateTime.now(),
        items: cartItems.map((item) => OrderItemModel(
          id: const Uuid().v4(),
          orderId: orderId,
          productId: item.productId,
          sellerId: item.product?.sellerId ?? '',
          quantity: item.quantity,
          priceAtPurchase: item.product?.effectivePrice ?? item.product?.price ?? 0,
          itemStatus: AppConstants.statusPending,
          productTitle: item.product?.title,
          productImage: (item.product?.images.isNotEmpty == true) ? item.product!.images.first : null,
        )).toList(),
      );
      ref.read(ordersProvider.notifier).addOrder(newOrderModel);

      if (mounted) {
        final successUri = transactionId != null
            ? '${AppRoutes.orderSuccess}?orderId=$orderId&trxId=$transactionId'
            : '${AppRoutes.orderSuccess}?orderId=$orderId';
        context.pushReplacement(successUri);
      }
    } catch (e) {
      if (mounted) {
        final errorMsg = _formatCheckoutError(e);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isPlacingOrder = false);
    }
  }

  String _formatCheckoutError(dynamic e) {
    final str = e.toString();
    if (str.contains('SocketException') ||
        str.contains('ClientException') ||
        str.contains('Failed host lookup') ||
        str.contains('Network') ||
        str.contains('Connecting timed out')) {
      return 'ইন্টারনেট সংযোগ বিচ্ছিন্ন হয়েছে। অনুগ্রহ করে ইন্টারনেট সংযোগ চেক করে পুনরায় চেষ্টা করুন।';
    }
    if (str.contains('পর্যাপ্ত স্টক নেই') || str.contains('out of stock')) {
      return str.replaceAll('Exception: ', '').replaceAll('PostgrestException: ', '');
    }
    return 'অর্ডার দিতে সমস্যা হয়েছে। অনুগ্রহ করে আবার চেষ্টা করুন।';
  }

  void _applyCoupon() {
    final code = _couponCtrl.text.trim().toUpperCase();
    if (code == 'BAZARIO10') {
      final cartTotal = ref.read(cartTotalProvider);
      setState(() {
        _couponApplied = true;
        _discountAmount = cartTotal * 0.1;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('কুপন প্রয়োগ হয়েছে! ১০% ছাড় পেয়েছেন।'),
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('কুপন কোডটি সঠিক নয়।'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cartTotal = ref.watch(cartTotalProvider);
    final cartItems = ref.watch(cartProvider).valueOrNull ?? [];
    const deliveryFee = 60.0;
    final finalTotal = (cartTotal - _discountAmount + deliveryFee) > 0
        ? (cartTotal - _discountAmount + deliveryFee)
        : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('চেকআউট'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Delivery info section
              _SectionCard(
                title: 'ডেলিভারি তথ্য',
                icon: Icons.location_on_outlined,
                child: Column(
                  children: [
                    BazarioTextField(
                      controller: _nameCtrl,
                      label: 'প্রাপকের নাম',
                      hint: 'আপনার নাম',
                      prefixIcon: Icons.person_outline_rounded,
                      validator: FormValidators.validateName,
                    ),
                    const SizedBox(height: 12),
                    BazarioTextField(
                      controller: _phoneCtrl,
                      label: 'মোবাইল নম্বর',
                      hint: '01XXXXXXXXX',
                      keyboardType: TextInputType.phone,
                      prefixIcon: Icons.phone_outlined,
                      validator: FormValidators.validatePhone,
                    ),
                    const SizedBox(height: 12),
                    BazarioTextField(
                      controller: _addressCtrl,
                      label: 'বাড়ি/ফ্ল্যাট নম্বর ও রাস্তা',
                      hint: 'বাড়ি ১২, রোড ৩, ব্লক সি',
                      prefixIcon: Icons.home_outlined,
                      validator: FormValidators.validateAddress,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: BazarioTextField(
                            controller: _areaCtrl,
                            label: 'এলাকা/থানা',
                            hint: 'ধানমন্ডি',
                            validator: (v) =>
                                FormValidators.validateRequired(
                                  v,
                                  fieldName: 'এলাকা',
                                ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: BazarioTextField(
                            controller: _cityCtrl,
                            label: 'জেলা/শহর',
                            hint: 'ঢাকা',
                            validator: (v) =>
                                FormValidators.validateRequired(
                                  v,
                                  fieldName: 'শহর',
                                ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Payment method
              _SectionCard(
                title: 'পেমেন্ট পদ্ধতি',
                icon: Icons.payment_rounded,
                child: Column(
                  children: [
                    _PaymentOption(
                      value: 'cash_on_delivery',
                      groupValue: _paymentMethod,
                      label: 'ক্যাশ অন ডেলিভারি',
                      subtitle: 'পণ্য হাতে পেয়ে নগদ টাকা পরিশোধ করুন',
                      icon: Icons.local_shipping_rounded,
                      brandColor: const Color(0xFF10B981),
                      onChanged: (v) =>
                          setState(() => _paymentMethod = v!),
                    ),
                    _PaymentOption(
                      value: 'sslcommerz',
                      groupValue: _paymentMethod,
                      label: 'SSLCommerz (কার্ড / এমএফএস / নেট ব্যাংকিং)',
                      subtitle: 'Sandbox ডামি গেটওয়ে (Visa, Master, bKash, Nagad)',
                      icon: Icons.shield_rounded,
                      brandColor: const Color(0xFF0F3F73),
                      onChanged: (v) =>
                          setState(() => _paymentMethod = v!),
                    ),
                    _PaymentOption(
                      value: 'bkash',
                      groupValue: _paymentMethod,
                      label: 'বিকাশ (bKash)',
                      subtitle: 'বিকাশ অনলাইন পেমেন্ট (ডেমো গেটওয়ে)',
                      icon: Icons.account_balance_wallet_rounded,
                      brandColor: const Color(0xFFE2136E),
                      onChanged: (v) =>
                          setState(() => _paymentMethod = v!),
                    ),
                    _PaymentOption(
                      value: 'nagad',
                      groupValue: _paymentMethod,
                      label: 'নগদ (Nagad)',
                      subtitle: 'নগদ অনলাইন পেমেন্ট (ডেমো গেটওয়ে)',
                      icon: Icons.account_balance_wallet_rounded,
                      brandColor: const Color(0xFFF7941D),
                      onChanged: (v) =>
                          setState(() => _paymentMethod = v!),
                    ),
                    _PaymentOption(
                      value: 'rocket',
                      groupValue: _paymentMethod,
                      label: 'রকেট (DBBL Rocket)',
                      subtitle: 'ডাচ-বাংলা রকেট পেমেন্ট (ডেমো গেটওয়ে)',
                      icon: Icons.rocket_launch_rounded,
                      brandColor: const Color(0xFF8C3494),
                      onChanged: (v) =>
                          setState(() => _paymentMethod = v!),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Coupon
              _SectionCard(
                title: 'কুপন কোড',
                icon: Icons.local_offer_outlined,
                child: Row(
                  children: [
                    Expanded(
                      child: BazarioTextField(
                        controller: _couponCtrl,
                        label: 'কুপন কোড',
                        hint: 'BAZARIO10',
                        prefixIcon: Icons.discount_outlined,
                        enabled: !_couponApplied,
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _couponApplied ? null : _applyCoupon,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(80, 52),
                      ),
                      child: Text(_couponApplied ? 'প্রয়োগ করা হয়েছে' : 'প্রয়োগ'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Order summary
              _SectionCard(
                title: 'অর্ডার সারাংশ',
                icon: Icons.receipt_long_outlined,
                child: Column(
                  children: [
                    _SummaryRow(
                      label: 'পণ্য মূল্য (${cartItems.length}টি)',
                      value:
                          '${AppConstants.currencySymbol}${cartTotal.toStringAsFixed(0)}',
                    ),
                    const SizedBox(height: 8),
                    _SummaryRow(
                      label: 'ডেলিভারি চার্জ',
                      value:
                          '${AppConstants.currencySymbol}${deliveryFee.toStringAsFixed(0)}',
                      valueColor: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                    if (_couponApplied) ...[
                      const SizedBox(height: 8),
                      _SummaryRow(
                        label: 'কুপন ছাড়',
                        value:
                            '-${AppConstants.currencySymbol}${_discountAmount.toStringAsFixed(0)}',
                        valueColor: AppColors.success,
                      ),
                    ],
                    const Divider(height: 24),
                    _SummaryRow(
                      label: 'সর্বমোট',
                      value:
                          '${AppConstants.currencySymbol}${finalTotal.toStringAsFixed(0)}',
                      isBold: true,
                      valueColor: AppColors.primary,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              BazarioButton(
                label: 'অর্ডার নিশ্চিত করুন',
                isLoading: _isPlacingOrder,
                onPressed: _isPlacingOrder ? null : _placeOrder,
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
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
              Icon(icon, size: 20, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimaryLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _PaymentOption extends StatelessWidget {
  final String value;
  final String groupValue;
  final String label;
  final String subtitle;
  final IconData icon;
  final Color? brandColor;
  final void Function(String?) onChanged;

  const _PaymentOption({
    required this.value,
    required this.groupValue,
    required this.label,
    required this.subtitle,
    required this.icon,
    this.brandColor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSelected = value == groupValue;
    return GestureDetector(
      onTap: () => onChanged(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? (brandColor != null
                  ? brandColor!.withValues(alpha: 0.12)
                  : AppColors.primaryContainer)
              : (isDark ? AppColors.cardDark : AppColors.backgroundLight),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? (brandColor ?? AppColors.primary) : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: (brandColor ?? AppColors.primary).withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: brandColor ?? (isSelected ? AppColors.primary : AppColors.textHintLight),
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary
                      : (isDark ? AppColors.textHintDark : AppColors.textHintLight),
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary,
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  final Color? valueColor;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.isBold = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: isBold
                ? textColor
                : (isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight),
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isBold ? 17 : 14,
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
            color: valueColor ?? textColor,
          ),
        ),
      ],
    );
  }
}
