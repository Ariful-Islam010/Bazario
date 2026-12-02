import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/admin_router.dart';
import '../../../core/theme/admin_theme.dart';
import '../providers/admin_auth_provider.dart';

class AdminLoginScreen extends ConsumerStatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  ConsumerState<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends ConsumerState<AdminLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await ref.read(adminAuthControllerProvider.notifier).signIn(
      email: _emailCtrl.text,
      password: _passwordCtrl.text,
    );

    if (!mounted) return;

    if (success) {
      context.go(AdminRoutes.dashboard);
    } else {
      final state = ref.read(adminAuthControllerProvider);
      state.whenOrNull(error: (error, _) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString()), backgroundColor: AdminColors.error),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(adminAuthControllerProvider);
    final isLoading = authState.isLoading;

    return Scaffold(
      backgroundColor: AdminColors.background,
      body: Container(
        color: AdminColors.background,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Logo & Brand
                      Center(
                        child: Column(
                          children: [
                            Container(
                              width: 90, height: 90,
                              decoration: BoxDecoration(gradient: AdminColors.primaryGradient, borderRadius: BorderRadius.circular(26), boxShadow: [BoxShadow(color: AdminColors.primary.withValues(alpha: 0.3), blurRadius: 24, offset: const Offset(0, 8))]),
                              child: const Icon(Icons.shopping_bag_rounded, color: Colors.white, size: 48),
                            ),
                            const SizedBox(height: 16),
                            const Text('Bazario Admin', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AdminColors.textPrimary, letterSpacing: -0.5)),
                            const Text('সুপার অ্যাডমিন পোর্টাল', style: TextStyle(color: AdminColors.textSecondary, fontSize: 13)),
                          ],
                        ),
                      ),

                      const SizedBox(height: 48),

                      const Text('প্রবেশ করুন', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AdminColors.textPrimary)),
                      const SizedBox(height: 6),
                      const Text('শুধুমাত্র অ্যাডমিন ব্যবহারকারীর অ্যাক্সেস আছে', style: TextStyle(color: AdminColors.textSecondary, fontSize: 13)),

                      const SizedBox(height: 32),

                      // Email
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        style: const TextStyle(color: AdminColors.textPrimary),
                        decoration: const InputDecoration(
                          labelText: 'অ্যাডমিন ইমেইল',
                          hintText: 'admin@bazario.com',
                          prefixIcon: Icon(Icons.mail_outline_rounded, color: AdminColors.textSecondary, size: 20),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'ইমেইল দিন';
                          if (!v.contains('@')) return 'সঠিক ইমেইল দিন';
                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      // Password
                      TextFormField(
                        controller: _passwordCtrl,
                        obscureText: _obscure,
                        style: const TextStyle(color: AdminColors.textPrimary),
                        decoration: InputDecoration(
                          labelText: 'পাসওয়ার্ড',
                          hintText: '••••••••',
                          prefixIcon: const Icon(Icons.lock_outline_rounded, color: AdminColors.textSecondary, size: 20),
                          suffixIcon: IconButton(
                            icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: AdminColors.textHint),
                            onPressed: () => setState(() => _obscure = !_obscure),
                          ),
                        ),
                        validator: (v) => (v == null || v.isEmpty) ? 'পাসওয়ার্ড দিন' : null,
                        onFieldSubmitted: (_) => _handleLogin(),
                      ),

                      const SizedBox(height: 32),

                      SizedBox(
                        width: double.infinity, height: 52,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : _handleLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AdminColors.primary, foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: isLoading
                              ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                              : const Text('অ্যাডমিন প্রবেশ', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                        ),
                      ),

                      const SizedBox(height: 24),

                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: AdminColors.infoBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: AdminColors.info.withValues(alpha: 0.3))),
                        child: const Row(children: [
                          Icon(Icons.info_outline_rounded, color: AdminColors.info, size: 18),
                          SizedBox(width: 10),
                          Expanded(child: Text('শুধুমাত্র admin রোলের অ্যাকাউন্ট এই পোর্টালে প্রবেশ করতে পারবে।', style: TextStyle(color: AdminColors.info, fontSize: 12, height: 1.5))),
                        ]),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
