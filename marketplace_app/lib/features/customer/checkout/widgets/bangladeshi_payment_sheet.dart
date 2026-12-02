import 'dart:math';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';

class PaymentResult {
  final bool isSuccess;
  final String method;
  final String transactionId;

  const PaymentResult({
    required this.isSuccess,
    required this.method,
    required this.transactionId,
  });
}

class BangladeshiPaymentSheet extends StatefulWidget {
  final String method; // 'bkash', 'nagad', 'rocket', 'upay'
  final double amount;

  const BangladeshiPaymentSheet({
    super.key,
    required this.method,
    required this.amount,
  });

  static Future<PaymentResult?> show({
    required BuildContext context,
    required String method,
    required double amount,
  }) {
    return showModalBottomSheet<PaymentResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => BangladeshiPaymentSheet(
        method: method,
        amount: amount,
      ),
    );
  }

  @override
  State<BangladeshiPaymentSheet> createState() => _BangladeshiPaymentSheetState();
}

class _BangladeshiPaymentSheetState extends State<BangladeshiPaymentSheet> {
  int _currentStep = 0; // 0: Phone, 1: OTP, 2: PIN, 3: Success
  final _phoneCtrl = TextEditingController(text: '01712345678');
  final _otpCtrl = TextEditingController(text: '1234');
  final _pinCtrl = TextEditingController(text: '12345');
  bool _isLoading = false;
  late String _trxId;

  @override
  void initState() {
    super.initState();
    final randomDigits = Random().nextInt(900000) + 100000;
    _trxId = 'TRX-${widget.method.toUpperCase()}-$randomDigits';
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  Color get _brandColor {
    switch (widget.method) {
      case 'bkash':
        return const Color(0xFFE2136E); // bKash Pink
      case 'nagad':
        return const Color(0xFFF7941D); // Nagad Orange
      case 'rocket':
        return const Color(0xFF8C3494); // Rocket Purple
      case 'upay':
        return const Color(0xFF005C9E); // Upay Blue
      default:
        return const Color(0xFF3D5AF1);
    }
  }

  String get _methodTitle {
    switch (widget.method) {
      case 'bkash':
        return 'বিকাশ পেমেন্ট গেটওয়ে';
      case 'nagad':
        return 'নগদ পেমেন্ট গেটওয়ে';
      case 'rocket':
        return 'রকেট পেমেন্ট গেটওয়ে';
      case 'upay':
        return 'উপায় পেমেন্ট গেটওয়ে';
      default:
        return 'অনলাইন পেমেন্ট';
    }
  }

  Future<void> _proceedToNextStep() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (_currentStep < 3) {
        _currentStep++;
      }
    });

    if (_currentStep == 3) {
      // Auto close with success after 1.5 seconds
      await Future.delayed(const Duration(milliseconds: 1400));
      if (!mounted) return;
      Navigator.pop(
        context,
        PaymentResult(
          isSuccess: true,
          method: widget.method,
          transactionId: _trxId,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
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
              // Header with Brand Color
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                decoration: BoxDecoration(
                  color: _brandColor,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.account_balance_wallet_rounded,
                        color: _brandColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _methodTitle,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'নিরাপদ ডেমো পেমেন্ট স্যান্ডবক্স',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white70),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Amount badge
              Container(
                margin: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: _brandColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _brandColor.withValues(alpha: 0.2)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'মোট প্রদেয় বিল:',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      '${AppConstants.currencySymbol}${widget.amount.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: _brandColor,
                      ),
                    ),
                  ],
                ),
              ),

              // Steps Content
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: _buildStepContent(),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildPhoneStep();
      case 1:
        return _buildOtpStep();
      case 2:
        return _buildPinStep();
      case 3:
        return _buildSuccessStep();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildPhoneStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'আপনার ${widget.method.toUpperCase()} অ্যাকাউন্ট নম্বর দিন:',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _phoneCtrl,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            hintText: '01XXXXXXXXX',
            prefixIcon: const Icon(Icons.phone_android_rounded),
            suffixIcon: TextButton(
              onPressed: () => _phoneCtrl.text = '01712345678',
              child: const Text('ডেমো', style: TextStyle(fontSize: 12)),
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _proceedToNextStep,
            style: ElevatedButton.styleFrom(
              backgroundColor: _brandColor,
              foregroundColor: Colors.white,
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : const Text('এগিয়ে যান (OTP পাঠান)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  Widget _buildOtpStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ভেরিফিকেশন কোড (OTP) লিখুন:',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          '${_phoneCtrl.text} নম্বরে ৪-সংখ্যার কোড পাঠানো হয়েছে (ডেমো কোড: 1234)',
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _otpCtrl,
          keyboardType: TextInputType.number,
          maxLength: 4,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 10),
          decoration: const InputDecoration(
            counterText: '',
            hintText: '1234',
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _proceedToNextStep,
            style: ElevatedButton.styleFrom(
              backgroundColor: _brandColor,
              foregroundColor: Colors.white,
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : const Text('কোড যাচাই করুন', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  Widget _buildPinStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'আপনার ${widget.method.toUpperCase()} পিন (PIN) নম্বর দিন:',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        const Text(
          'নিরাপদ ডেমো পেমেন্টের জন্য পিন লিখুন (ডেমো পিন: 12345)',
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _pinCtrl,
          obscureText: true,
          keyboardType: TextInputType.number,
          maxLength: 5,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 8),
          decoration: const InputDecoration(
            counterText: '',
            hintText: '•••••',
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _proceedToNextStep,
            style: ElevatedButton.styleFrom(
              backgroundColor: _brandColor,
              foregroundColor: Colors.white,
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : Text(
                    'পেমেন্ট সম্পন্ন করুন (${AppConstants.currencySymbol}${widget.amount.toStringAsFixed(0)})',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildSuccessStep() {
    return Column(
      children: [
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_circle_rounded,
            color: Colors.green,
            size: 64,
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'পেমেন্ট সফল হয়েছে!',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'ট্রানজ্যাকশন আইডি: $_trxId',
          style: const TextStyle(fontSize: 13, color: Colors.grey),
        ),
        const SizedBox(height: 16),
        const LinearProgressIndicator(),
      ],
    );
  }
}
