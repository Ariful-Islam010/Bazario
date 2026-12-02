import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/validators/form_validators.dart';
import '../../../../shared/widgets/bazario_text_field.dart';
import '../../../../shared/widgets/bazario_button.dart';
import '../../../auth/providers/auth_provider.dart';
import '../providers/profile_avatar_provider.dart';
import '../widgets/avatar_picker_dialog.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});
  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProvider);
    _nameCtrl = TextEditingController(
        text: user?.userMetadata?['full_name'] as String? ?? '');
    _phoneCtrl = TextEditingController(
        text: user?.userMetadata?['phone'] as String? ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final client = ref.read(supabaseClientProvider);
      final currentAvatar = ref.read(profileAvatarProvider);
      await client.auth.updateUser(
        UserAttributes(
          data: {
            'full_name': _nameCtrl.text.trim(),
            'phone': _phoneCtrl.text.trim(),
            if (currentAvatar != null) 'avatar_url': currentAvatar,
          },
        ),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('প্রোফাইল সফলভাবে আপডেট হয়েছে'),
            backgroundColor: AppColors.success,
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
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
    final localAvatar = ref.watch(profileAvatarProvider);
    final user = ref.watch(currentUserProvider);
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
        title: const Text('প্রোফাইল সম্পাদনা'),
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
              const SizedBox(height: 12),
              // Avatar with camera badge
              Center(
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    GestureDetector(
                      onTap: () => AvatarPickerDialog.show(context, ref),
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary.withValues(alpha: 0.1),
                          border: Border.all(color: AppColors.primary, width: 2.5),
                          image: avatarImage != null
                              ? DecorationImage(
                                  image: avatarImage,
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: avatarImage == null
                            ? const Center(
                                child: Icon(
                                  Icons.person_rounded,
                                  size: 54,
                                  color: AppColors.primary,
                                ),
                              )
                            : null,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => AvatarPickerDialog.show(context, ref),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.35),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.camera_alt_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () => AvatarPickerDialog.show(context, ref),
                icon: const Icon(Icons.edit_rounded, size: 16),
                label: const Text('ছবি পরিবর্তন করুন'),
              ),
              const SizedBox(height: 24),
              BazarioTextField(
                controller: _nameCtrl,
                label: 'পূর্ণ নাম',
                prefixIcon: Icons.person_outline_rounded,
                validator: FormValidators.validateName,
              ),
              const SizedBox(height: 16),
              BazarioTextField(
                controller: _phoneCtrl,
                label: 'মোবাইল নম্বর',
                keyboardType: TextInputType.phone,
                prefixIcon: Icons.phone_outlined,
                validator: FormValidators.validatePhone,
              ),
              const SizedBox(height: 32),
              BazarioButton(
                label: 'সেভ করুন',
                isLoading: _isSaving,
                onPressed: _isSaving ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
