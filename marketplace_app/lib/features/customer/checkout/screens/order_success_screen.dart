import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';

class OrderSuccessScreen extends StatelessWidget {
  final String orderId;
  const OrderSuccessScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120, height: 120,
                decoration: const BoxDecoration(color: AppColors.successContainer, shape: BoxShape.circle),
                child: const Icon(Icons.check_circle_rounded, size: 72, color: AppColors.success),
              ),
              const SizedBox(height: 32),
              const Text('অর্ডার সফল!', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.textPrimaryLight)),
              const SizedBox(height: 12),
              const Text('আপনার অর্ডার সফলভাবে গ্রহণ করা হয়েছে। শীঘ্রই আপনার কাছে পৌঁছে দেওয়া হবে।',
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: AppColors.textSecondaryLight, height: 1.6)),
              const SizedBox(height: 12),
              Text('অর্ডার আইডি: #',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primary)),
              const SizedBox(height: 40),
              SizedBox(width: double.infinity, height: 52,
                child: ElevatedButton(onPressed: () => context.go(AppRoutes.orders), child: const Text('আমার অর্ডার দেখুন'))),
              const SizedBox(height: 12),
              SizedBox(width: double.infinity, height: 52,
                child: OutlinedButton(onPressed: () => context.go(AppRoutes.home), child: const Text('কেনাকাটা চালিয়ে যান'))),
            ],
          ),
        ),
      ),
    );
  }
}
