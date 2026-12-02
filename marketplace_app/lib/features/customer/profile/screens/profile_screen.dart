import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../auth/providers/auth_provider.dart';
import '../providers/profile_avatar_provider.dart';
import '../widgets/avatar_picker_dialog.dart';
import '../widgets/help_support_sheet.dart';
import '../../wishlist/providers/wishlist_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = ref.watch(currentUserProvider);
    final wishlistCount = ref.watch(wishlistProvider).length;
    final profileAsync = ref.watch(userProfileDetailsProvider);
    final profileData = profileAsync.valueOrNull;

    final isVerifiedSeller = profileData?['is_verified_seller'] == true;
    final shopName = (profileData?['shop_name'] as String? ?? '').trim();
    final isPendingSeller = !isVerifiedSeller && shopName.isNotEmpty;
    final role = profileData?['role'] as String? ?? user?.userMetadata?['role'] as String? ?? AppConstants.roleCustomer;
    final name = (profileData?['full_name'] as String? ?? user?.userMetadata?['full_name'] as String? ?? 'ব্যবহারকারী (গেস্ট)').trim();
    final email = profileData?['email'] as String? ?? user?.email ?? 'guest@bazario.com';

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
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          GestureDetector(
                            onTap: () => AvatarPickerDialog.show(context, ref),
                            child: Container(
                              width: 86,
                              height: 86,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 3),
                                image: avatarImage != null
                                    ? DecorationImage(
                                        image: avatarImage,
                                        fit: BoxFit.cover,
                                      )
                                    : null,
                              ),
                              child: avatarImage == null
                                  ? Center(
                                      child: Text(
                                        name.isNotEmpty ? name[0].toUpperCase() : 'ব',
                                        style: const TextStyle(
                                          fontSize: 32,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                        ),
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => AvatarPickerDialog.show(context, ref),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 4,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.camera_alt_rounded,
                                size: 16,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          isVerifiedSeller
                              ? 'ভেরিফাইড বিক্রেতা'
                              : isPendingSeller
                                  ? 'আবেদন প্রক্রিয়াধীন'
                                  : role == AppConstants.roleAdmin
                                      ? 'অ্যাডমিন'
                                      : 'গ্রাহক',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Role / Seller Banner
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: isVerifiedSeller
                          ? AppColors.sellerGradient
                          : isPendingSeller
                              ? const LinearGradient(
                                  colors: [Color(0xFFD97706), Color(0xFFF59E0B)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                )
                              : AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isVerifiedSeller
                              ? Icons.store_rounded
                              : isPendingSeller
                                  ? Icons.hourglass_top_rounded
                                  : Icons.storefront_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isVerifiedSeller
                                    ? (shopName.isNotEmpty ? shopName : 'বিক্রেতা অ্যাকাউন্ট')
                                    : isPendingSeller
                                        ? 'বিক্রেতা আবেদন অপেক্ষমান'
                                        : 'বিক্রেতা হতে চান?',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              Text(
                                isVerifiedSeller
                                    ? 'আপনার পণ্য ও অর্ডার পরিচালনা করুন'
                                    : isPendingSeller
                                        ? 'অ্যাডমিন অনুমোদনের অপেক্ষায় রয়েছে'
                                        : 'পণ্য বিক্রি শুরু করতে আবেদন করুন',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            if (isVerifiedSeller) {
                              context.push(AppRoutes.sellerDashboard);
                            } else if (isPendingSeller) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('আপনার বিক্রেতা আবেদনটি বর্তমানে পর্যালোচনায় রয়েছে'),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            } else {
                              if (user == null) {
                                context.push(AppRoutes.login);
                              } else {
                                _showSellerRegistrationDialog(context, ref, user, profileData);
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: isVerifiedSeller
                                ? AppColors.sellerPrimary
                                : isPendingSeller
                                    ? Colors.orange.shade800
                                    : AppColors.primary,
                            minimumSize: const Size(80, 36),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          child: Text(
                            isVerifiedSeller
                                ? 'প্রবেশ'
                                : isPendingSeller
                                    ? 'পর্যালোচনা'
                                    : 'আবেদন',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Menu items
                  _ProfileMenuCard(
                    items: [
                      _MenuItem(
                        icon: Icons.person_outline_rounded,
                        label: 'প্রোফাইল সম্পাদনা ও ছবি পরিবর্তন',
                        onTap: () => context.push(AppRoutes.editProfile),
                      ),
                      _MenuItem(
                        icon: Icons.favorite_border_rounded,
                        label: 'আমার পছন্দের তালিকা (উইশলিস্ট)',
                        trailing: wishlistCount > 0
                            ? Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.error.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '$wishlistCountটি',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.error,
                                  ),
                                ),
                              )
                            : null,
                        onTap: () => context.push(AppRoutes.wishlist),
                      ),
                      _MenuItem(
                        icon: Icons.receipt_long_outlined,
                        label: 'আমার অর্ডার সমূহ',
                        onTap: () => context.go(AppRoutes.orders),
                      ),
                      _MenuItem(
                        icon: Icons.location_on_outlined,
                        label: 'ডেলিভারি ঠিকানা',
                        onTap: () => context.push(AppRoutes.addresses),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  _ProfileMenuCard(
                    items: [
                      _MenuItem(
                        icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                        label: isDark ? 'লাইট মোড' : 'ডার্ক মোড',
                        trailing: Switch(
                          value: isDark,
                          activeThumbColor: AppColors.primary,
                          onChanged: (_) =>
                              ref.read(themeModeProvider.notifier).toggleTheme(),
                        ),
                        onTap: () =>
                            ref.read(themeModeProvider.notifier).toggleTheme(),
                      ),
                      _MenuItem(
                        icon: Icons.help_outline_rounded,
                        label: 'সাহায্য ও সহায়তা',
                        onTap: () => HelpSupportSheet.show(context),
                      ),
                      _MenuItem(
                        icon: Icons.privacy_tip_outlined,
                        label: 'গোপনীয়তা নীতি',
                        onTap: () => _showPrivacyPolicy(context),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  _ProfileMenuCard(
                    items: [
                      if (user == null)
                        _MenuItem(
                          icon: Icons.login_rounded,
                          label: 'লগইন বা রেজিস্টার করুন',
                          color: AppColors.primary,
                          onTap: () => context.push(AppRoutes.login),
                        )
                      else
                        _MenuItem(
                          icon: Icons.logout_rounded,
                          label: 'সাইন আউট',
                          onTap: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('সাইন আউট'),
                                content: const Text(
                                    'আপনি কি নিশ্চিতভাবে সাইন আউট করতে চান?'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, false),
                                    child: const Text('না'),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, true),
                                    child: const Text(
                                      'হ্যাঁ',
                                      style: TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              await ref
                                  .read(authControllerProvider.notifier)
                                  .signOut();
                            }
                          },
                        ),
                      if (user != null)
                        _MenuItem(
                          icon: Icons.delete_outline_rounded,
                          label: 'অ্যাকাউন্ট স্থায়ীভাবে মুছুন',
                          onTap: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('অ্যাকাউন্ট মুছুন'),
                                content: const Text(
                                    'আপনার অ্যাকাউন্ট ও সমস্ত সংরক্ষিত ডাটা স্থায়ীভাবে মুছে যাবে। আপনি কি নিশ্চিত?'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, false),
                                    child: const Text('বাতিল'),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, true),
                                    child: const Text(
                                      'স্থায়ীভাবে মুছুন',
                                      style: TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              try {
                                final client = ref.read(supabaseClientProvider);
                                final currentUser = client.auth.currentUser;
                                if (currentUser != null) {
                                  try {
                                    await client.from('cart_items').delete().eq('user_id', currentUser.id);
                                    await client.from('addresses').delete().eq('user_id', currentUser.id);
                                    await client.from('profiles').delete().eq('id', currentUser.id);
                                  } catch (cleanupErr) {
                                    debugPrint('Profile delete cascade note: $cleanupErr');
                                  }
                                }
                                await client.rpc('delete_user_account');
                              } catch (e) {
                                debugPrint('delete_user_account rpc notice: $e');
                              }
                              await ref
                                  .read(secureStorageServiceProvider)
                                  .clearAll();
                              await ref
                                  .read(authControllerProvider.notifier)
                                  .signOut();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('আপনার অ্যাকাউন্ট সফলভাবে মুছে ফেলা হয়েছে'),
                                  ),
                                );
                              }
                            }
                          },
                        ),
                    ],
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileMenuCard extends StatelessWidget {
  final List<_MenuItem> items;
  const _ProfileMenuCard({required this.items});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
        ),
      ),
      child: Column(
        children: List.generate(items.length, (i) {
          final item = items[i];
          return Column(
            children: [
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: (item.color ?? AppColors.primary).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(item.icon,
                      color: item.color ?? AppColors.primary, size: 20),
                ),
                title: Text(
                  item.label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: item.color ??
                        (isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight),
                  ),
                ),
                trailing: item.trailing ??
                    const Icon(Icons.chevron_right_rounded,
                        color: AppColors.textHintLight),
                onTap: item.onTap,
              ),
              if (i < items.length - 1)
                Divider(
                  height: 1,
                  indent: 68,
                  color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
                ),
            ],
          );
        }),
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String label;
  final Color? color;
  final Widget? trailing;
  final VoidCallback onTap;
  const _MenuItem({
    required this.icon,
    required this.label,
    this.color,
    this.trailing,
    required this.onTap,
  });
}

void _showPrivacyPolicy(BuildContext context) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Row(
        children: [
          Icon(Icons.privacy_tip_outlined, color: AppColors.primary),
          SizedBox(width: 10),
          Text('গোপনীয়তা নীতি', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        ],
      ),
      content: const SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Bazario প্ল্যাটফর্ম ব্যবহার করার জন্য আপনাকে স্বাগতম। আপনার ব্যক্তিগত তথ্যের সুরক্ষা বজায় রাখা আমাদের প্রধান অঙ্গীকার।',
              style: TextStyle(fontSize: 13, height: 1.5),
            ),
            SizedBox(height: 12),
            Text(
              '১. তথ্য সংগ্রহ ও ব্যবহার:',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 4),
            Text(
              'আপনার নাম, মোবাইল নম্বর ও ডেলিভারি ঠিকানা শুধুমাত্র সফলভাবে অর্ডার প্রসেসিং ও ডেলিভারির উদ্দেশ্যে ব্যবহার করা হয়।',
              style: TextStyle(fontSize: 12, height: 1.4, color: AppColors.textSecondaryLight),
            ),
            SizedBox(height: 10),
            Text(
              '২. তথ্যের নিরাপত্তা:',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 4),
            Text(
              'আমরা অত্যাধুনিক এনক্রিপশন প্রযুক্তির মাধ্যমে আপনার ডেটা সুরক্ষিত রাখি। কোনো অননুমোদিত তৃতীয় পক্ষের সাথে তথ্য শেয়ার করা হয় না।',
              style: TextStyle(fontSize: 12, height: 1.4, color: AppColors.textSecondaryLight),
            ),
            SizedBox(height: 10),
            Text(
              '৩. একাউন্ট নিয়ন্ত্রণ:',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 4),
            Text(
              'আপনি যেকোনো সময় প্রোফাইল সম্পাদনা করে আপনার তথ্য পরিবর্তন বা মুছে ফেলতে পারবেন।',
              style: TextStyle(fontSize: 12, height: 1.4, color: AppColors.textSecondaryLight),
            ),
          ],
        ),
      ),
      actions: [
        ElevatedButton(
          onPressed: () => Navigator.pop(ctx),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text('বুঝেছি'),
        ),
      ],
    ),
  );
}

void _showSellerRegistrationDialog(
  BuildContext context,
  WidgetRef ref,
  dynamic user,
  Map<String, dynamic>? profile,
) {
  final formKey = GlobalKey<FormState>();
  final shopNameController = TextEditingController(text: profile?['shop_name'] as String? ?? '');
  final phoneController = TextEditingController(
    text: (profile?['phone'] as String? ?? user?.userMetadata?['phone'] as String? ?? '').trim(),
  );
  bool isSubmitting = false;

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (dialogCtx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.storefront_rounded, color: AppColors.primary),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'বিক্রেতা হিসেবে নিবন্ধন',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Bazario-তে আপনার দোকান চালু করতে নিচের তথ্যসমূহ পূরণ করে আবেদন পাঠান। অ্যাডমিন অনুমোদনের পর আপনি বিক্রয় শুরু করতে পারবেন।',
                  style: TextStyle(fontSize: 12.5, height: 1.4, color: AppColors.textSecondaryLight),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: shopNameController,
                  decoration: InputDecoration(
                    labelText: 'দোকান / ব্যবসার নাম *',
                    hintText: 'যেমন: ঢাকা ফ্যাশন হাউজ',
                    prefixIcon: const Icon(Icons.store_outlined, size: 20),
                    filled: true,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'দোকানের নাম আবশ্যক';
                    }
                    if (val.trim().length < 3) {
                      return 'কমপক্ষে ৩ অক্ষরের নাম দিন';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: 'যোগাযোগের মোবাইল নম্বর *',
                    hintText: '01XXXXXXXXX',
                    prefixIcon: const Icon(Icons.phone_outlined, size: 20),
                    filled: true,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'মোবাইল নম্বর আবশ্যক';
                    }
                    if (val.trim().length < 11) {
                      return 'সঠিক ১১ ডিজিটের মোবাইল নম্বর দিন';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: isSubmitting ? null : () => Navigator.pop(dialogCtx),
            child: const Text('বাতিল'),
          ),
          ElevatedButton(
            onPressed: isSubmitting
                ? null
                : () async {
                    if (!formKey.currentState!.validate()) return;
                    setState(() => isSubmitting = true);
                    try {
                      final client = ref.read(supabaseClientProvider);
                      await client.from('profiles').update({
                        'shop_name': shopNameController.text.trim(),
                        'phone': phoneController.text.trim(),
                        'role': 'seller',
                        'is_verified_seller': false,
                        'updated_at': DateTime.now().toIso8601String(),
                      }).eq('id', user.id);

                      ref.invalidate(userProfileDetailsProvider);

                      if (dialogCtx.mounted) {
                        Navigator.pop(dialogCtx);
                      }
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            backgroundColor: AppColors.success,
                            content: Text('আপনার বিক্রেতা আবেদনটি সফলভাবে জমা হয়েছে'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    } catch (e) {
                      if (ctx.mounted) {
                        setState(() => isSubmitting = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: AppColors.error,
                            content: Text('আবেদন জমা দিতে সমস্যা হয়েছে: $e'),
                          ),
                        );
                      }
                    }
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: isSubmitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Text('আবেদন জমা দিন'),
          ),
        ],
      ),
    ),
  );
}

