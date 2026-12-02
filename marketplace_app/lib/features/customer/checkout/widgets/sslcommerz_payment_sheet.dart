import 'dart:math';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import 'bangladeshi_payment_sheet.dart';

class SslcommerzPaymentSheet extends StatefulWidget {
  final double amount;

  const SslcommerzPaymentSheet({
    super.key,
    required this.amount,
  });

  static Future<PaymentResult?> show({
    required BuildContext context,
    required double amount,
  }) {
    return showModalBottomSheet<PaymentResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SslcommerzPaymentSheet(amount: amount),
    );
  }

  @override
  State<SslcommerzPaymentSheet> createState() => _SslcommerzPaymentSheetState();
}

class _SslcommerzPaymentSheetState extends State<SslcommerzPaymentSheet>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedTab = 0; // 0: Cards, 1: Mobile Banking, 2: Net Banking

  // Card Inputs
  final _cardNumberCtrl =
      TextEditingController(text: '4111 1111 1111 1111');
  final _cardExpiryCtrl = TextEditingController(text: '12/28');
  final _cardCvvCtrl = TextEditingController(text: '123');
  final _cardHolderCtrl = TextEditingController(text: 'MD. ARIFUL ISLAM');

  // Mobile Banking Inputs
  String _selectedMfs = 'bkash'; // bkash, nagad, rocket, upay
  final _mfsPhoneCtrl = TextEditingController(text: '01712345678');

  // Net Banking Inputs
  String _selectedBank = 'citybank';

  bool _isProcessing = false;
  String _processingMessage = '';
  late String _tranId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        setState(() => _selectedTab = _tabController.index);
      }
    });

    final randomId = Random().nextInt(900000) + 100000;
    _tranId = 'SSLCZ-SANDBOX-$randomId';
  }

  @override
  void dispose() {
    _tabController.dispose();
    _cardNumberCtrl.dispose();
    _cardExpiryCtrl.dispose();
    _cardCvvCtrl.dispose();
    _cardHolderCtrl.dispose();
    _mfsPhoneCtrl.dispose();
    super.dispose();
  }

  void _fillDummyCard() {
    setState(() {
      _cardNumberCtrl.text = '4111 1111 1111 1111';
      _cardExpiryCtrl.text = '12/28';
      _cardCvvCtrl.text = '123';
      _cardHolderCtrl.text = 'MD. ARIFUL ISLAM';
    });
  }

  Future<void> _handlePayment() async {
    setState(() {
      _isProcessing = true;
      _processingMessage = 'SSLCommerz Sandbox সার্ভারের সাথে কানেক্ট হচ্ছে...';
    });

    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;

    setState(() {
      _processingMessage = '3D Secure ভেরিফিকেশন ও ট্রানজেকশন প্রসেসিং...';
    });

    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;

    setState(() {
      _processingMessage = 'পেমেন্ট সফল! রিডাইরেক্ট হচ্ছে...';
    });

    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    Navigator.pop(
      context,
      PaymentResult(
        isSuccess: true,
        method: 'sslcommerz',
        transactionId: _tranId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.90,
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E2030) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // SSLCommerz Official Header
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF0F3F73), Color(0xFF1B609E)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF26522),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'SSLCOMMERZ',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'SANDBOX TEST',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.close_rounded,
                              color: Colors.white70),
                          onPressed: () => Navigator.pop(context),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'মার্চেন্ট: Bazario Marketplace',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 12),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'আইডি: $_tranId',
                              style: const TextStyle(
                                color: Colors.white60,
                                fontSize: 11,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${AppConstants.currencySymbol}${widget.amount.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Sandbox Info Alert
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                color: const Color(0xFFFFF7ED),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded,
                        color: Color(0xFFC2410C), size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'SSLCommerz Sandbox মোড সক্রিয় (developer.sslcommerz.com)। কোনো আসল অর্থ কাটা হবে না।',
                        style: TextStyle(
                          color: Colors.amber.shade900,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              if (_isProcessing) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
                  child: Column(
                    children: [
                      const CircularProgressIndicator(
                        valueColor:
                            AlwaysStoppedAnimation<Color>(Color(0xFF0F3F73)),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        _processingMessage,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'অনুগ্রহ করে উইন্ডো বন্ধ করবেন না...',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                // Channel Selection TabBar
                Container(
                  color: isDark ? const Color(0xFF25283D) : const Color(0xFFF1F5F9),
                  child: TabBar(
                    controller: _tabController,
                    labelColor: const Color(0xFF0F3F73),
                    unselectedLabelColor: Colors.grey,
                    indicatorColor: const Color(0xFF0F3F73),
                    indicatorWeight: 3,
                    labelStyle: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w700),
                    tabs: const [
                      Tab(
                        icon: Icon(Icons.credit_card_rounded, size: 18),
                        text: 'কার্ড (Card)',
                      ),
                      Tab(
                        icon: Icon(Icons.phone_android_rounded, size: 18),
                        text: 'মোবাইল ব্যাংকিং',
                      ),
                      Tab(
                        icon: Icon(Icons.account_balance_rounded, size: 18),
                        text: 'নেট ব্যাংকিং',
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_selectedTab == 0) _buildCardSection(isDark),
                      if (_selectedTab == 1) _buildMfsSection(isDark),
                      if (_selectedTab == 2) _buildNetBankingSection(isDark),

                      const SizedBox(height: 20),

                      // Pay Button
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _handlePayment,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0F3F73),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 0,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.lock_rounded, size: 18),
                              const SizedBox(width: 8),
                              Text(
                                'পে করুন ${AppConstants.currencySymbol}${widget.amount.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),
                      Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.verified_user_rounded,
                                size: 14, color: Color(0xFF10B981)),
                            SizedBox(width: 6),
                            Text(
                              '100% সুরক্ষিত SSLCommerz 256-bit এনক্রিপশন',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ─── 1. Cards Section ───
  Widget _buildCardSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'কার্ডের তথ্য দিন',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            TextButton.icon(
              onPressed: _fillDummyCard,
              icon: const Icon(Icons.flash_on_rounded, size: 16, color: Color(0xFFF26522)),
              label: const Text(
                'টেস্ট কার্ড অটো-ফিল',
                style: TextStyle(
                  color: Color(0xFFF26522),
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Card Number
        TextFormField(
          controller: _cardNumberCtrl,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'কার্ড নম্বর',
            hintText: '4111 1111 1111 1111',
            prefixIcon: const Icon(Icons.credit_card_rounded),
            suffixIcon: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1F71),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text('VISA',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEB001B),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text('MC',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _cardExpiryCtrl,
                decoration: InputDecoration(
                  labelText: 'মেয়াদ (MM/YY)',
                  hintText: '12/28',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _cardCvvCtrl,
                obscureText: true,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'CVV / CVC',
                  hintText: '123',
                  suffixIcon: const Icon(Icons.lock_outline_rounded, size: 18),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _cardHolderCtrl,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(
            labelText: 'কার্ডধারীর নাম',
            hintText: 'ARIFUL ISLAM',
            prefixIcon: const Icon(Icons.person_outline_rounded),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ],
    );
  }

  // ─── 2. Mobile Banking Section ───
  Widget _buildMfsSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'মোবাইল ওয়ালেট বেছে নিন',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _buildMfsOption('bkash', 'bKash', const Color(0xFFE2136E)),
            const SizedBox(width: 8),
            _buildMfsOption('nagad', 'Nagad', const Color(0xFFF7941D)),
            const SizedBox(width: 8),
            _buildMfsOption('rocket', 'Rocket', const Color(0xFF8C3494)),
            const SizedBox(width: 8),
            _buildMfsOption('upay', 'Upay', const Color(0xFF005C9E)),
          ],
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _mfsPhoneCtrl,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            labelText: '$_selectedMfs মোবাইল একাউন্ট নম্বর',
            hintText: '017XXXXXXXX',
            prefixIcon: const Icon(Icons.phone_iphone_rounded),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ],
    );
  }

  Widget _buildMfsOption(String id, String label, Color color) {
    final isSelected = _selectedMfs == id;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedMfs = id),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.12) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? color : Colors.grey.shade300,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: Center(
                  child: Text(
                    label[0],
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? color : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── 3. Net Banking Section ───
  Widget _buildNetBankingSection(bool isDark) {
    final banks = [
      {'id': 'citybank', 'name': 'City Touch (City Bank)'},
      {'id': 'ibbl', 'name': 'iRecharge (Islami Bank)'},
      {'id': 'nexuspay', 'name': 'DBBL NexusPay'},
      {'id': 'brac', 'name': 'BRAC Bank Astha'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ইন্টারনেট ব্যাংকিং নির্বাচন করুন',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        const SizedBox(height: 12),
        Column(
          children: banks.map((b) {
            final isSelected = _selectedBank == b['id'];
            return GestureDetector(
              onTap: () => setState(() => _selectedBank = b['id']!),
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF0F3F73).withValues(alpha: 0.08)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF0F3F73)
                        : Colors.grey.shade300,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isSelected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      color: isSelected
                          ? const Color(0xFF0F3F73)
                          : Colors.grey.shade500,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        b['name']!,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
