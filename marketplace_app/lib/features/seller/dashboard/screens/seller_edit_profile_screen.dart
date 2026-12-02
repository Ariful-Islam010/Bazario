import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/bazario_button.dart';
import '../../../../shared/widgets/bazario_text_field.dart';
import '../../../../shared/validators/form_validators.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../customer/profile/providers/profile_avatar_provider.dart';
import '../../../customer/profile/widgets/avatar_picker_dialog.dart';

class SellerEditProfileScreen extends ConsumerStatefulWidget {
  const SellerEditProfileScreen({super.key});

  @override
  ConsumerState<SellerEditProfileScreen> createState() => _SellerEditProfileScreenState();
}

class _SellerEditProfileScreenState extends ConsumerState<SellerEditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _shopNameCtrl;
  late final TextEditingController _ownerNameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _bioCtrl;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProvider);
    final meta = user?.userMetadata ?? {};
    _shopNameCtrl = TextEditingController(
      text: meta['shop_name'] as String? ?? meta['full_name'] as String? ?? 'আমার শপ',
    );
    _ownerNameCtrl = TextEditingController(
      text: meta['full_name'] as String? ?? '',
    );
    _phoneCtrl = TextEditingController(
      text: meta['phone'] as String? ?? '',
    );
    _addressCtrl = TextEditingController(
      text: meta['shop_address'] as String? ?? '',
    );
    _bioCtrl = TextEditingController(
      text: meta['shop_bio'] as String? ?? '',
    );
  }

  @override
  void dispose() {
    _shopNameCtrl.dispose();
    _ownerNameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final client = ref.read(supabaseClientProvider);
      final currentAvatar = ref.read(profileAvatarProvider);
      final user = ref.read(currentUserProvider);

      final updateData = {
        'shop_name': _shopNameCtrl.text.trim(),
        'full_name': _ownerNameCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        'shop_address': _addressCtrl.text.trim(),
        'shop_bio': _bioCtrl.text.trim(),
        if (currentAvatar != null) 'avatar_url': currentAvatar,
      };

      // 1. Update Auth metadata
      await client.auth.updateUser(
        UserAttributes(data: updateData),
      );

      // 2. Update profiles table if user logged in
      if (user != null) {
        try {
          await client.from('profiles').update({
            'full_name': _ownerNameCtrl.text.trim(),
            'phone': _phoneCtrl.text.trim(),
            if (currentAvatar != null) 'avatar_url': currentAvatar,
          }).eq('id', user.id);
        } catch (e) {
          debugPrint('Seller profiles table update note: $e');
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('দোকানের তথ্য সফলভাবে আপডেট হয়েছে'),
            backgroundColor: AppColors.success,
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('আপডেট করতে ব্যর্থ: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = ref.watch(currentUserProvider);
    final localAvatar = ref.watch(profileAvatarProvider);
    final userAvatar = user?.userMetadata?['avatar_url'] as String?;
    final avatar = localAvatar ?? userAvatar;

    ImageProvider? avatarImage;
    if (avatar != null && avatar.isNotEmpty) {
      if (avatar.startsWith('http://') || avatar.startsWith('https://')) {
        avatarImage = CachedNetworkImageProvider(avatar);
      } else {
        avatarImage = FileImage(File(avatar));
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('বিক্রেতা প্রোফাইল সম্পাদনা'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Profile / Store Logo with Camera badge
              Center(
                child: Stack(
                  children: [
                    GestureDetector(
                      onTap: () => AvatarPickerDialog.show(context, ref),
                      child: Container(
                        width: 104,
                        height: 104,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.sellerPrimary, width: 3),
                          color: AppColors.sellerLight,
                          image: avatarImage != null
                              ? DecorationImage(
                                  image: avatarImage,
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: avatarImage == null
                            ? Center(
                                child: Icon(
                                  Icons.store_rounded,
                                  size: 48,
                                  color: AppColors.sellerPrimary,
                                ),
                              )
                            : null,
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: () => AvatarPickerDialog.show(context, ref),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: const BoxDecoration(
                            color: AppColors.sellerPrimary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.camera_alt_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),
              Text(
                'দোকানের লোগো / প্রোফাইল ছবি পরিবর্তন করুন',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                ),
              ),

              const SizedBox(height: 24),

              // Shop Name
              BazarioTextField(
                controller: _shopNameCtrl,
                label: 'দোকানের নাম *',
                prefixIcon: Icons.store_mall_directory_rounded,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'দোকানের নাম আবশ্যক' : null,
              ),

              const SizedBox(height: 16),

              // Owner Name
              BazarioTextField(
                controller: _ownerNameCtrl,
                label: 'মালিকের নাম *',
                prefixIcon: Icons.person_outline_rounded,
                validator: FormValidators.validateName,
              ),

              const SizedBox(height: 16),

              // Phone
              BazarioTextField(
                controller: _phoneCtrl,
                label: 'মোবাইল নম্বর *',
                keyboardType: TextInputType.phone,
                prefixIcon: Icons.phone_outlined,
                validator: FormValidators.validatePhone,
              ),

              const SizedBox(height: 16),

              // Address
              BazarioTextField(
                controller: _addressCtrl,
                label: 'দোকানের ঠিকানা',
                prefixIcon: Icons.location_on_outlined,
              ),

              const SizedBox(height: 16),

              // Bio
              BazarioTextField(
                controller: _bioCtrl,
                label: 'দোকান সম্পর্কে সংক্ষিপ্ত তথ্য (Bio)',
                prefixIcon: Icons.info_outline_rounded,
                maxLines: 3,
              ),

              const SizedBox(height: 32),

              // Save Button
              BazarioButton(
                label: 'সংরক্ষণ করুন',
                isLoading: _isSaving,
                onPressed: _isSaving ? null : _save,
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
