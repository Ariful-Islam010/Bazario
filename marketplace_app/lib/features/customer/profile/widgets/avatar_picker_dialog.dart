import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/profile_avatar_provider.dart';

class AvatarPickerDialog {
  AvatarPickerDialog._();

  static void show(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'প্রোফাইল ছবি পরিবর্তন করুন',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  'ক্যামেরা দিয়ে নতুন ছবি তুলুন অথবা গ্যালারি থেকে নির্বাচন করুন',
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  ),
                ),
                const SizedBox(height: 24),

                // Real Camera / Gallery / Remove options only
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _ActionOption(
                      icon: Icons.photo_camera_rounded,
                      label: 'ক্যামেরা',
                      color: AppColors.primary,
                      onTap: () async {
                        Navigator.pop(ctx);
                        final ok = await ref.read(profileAvatarProvider.notifier).pickFromCamera();
                        if (ok && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('প্রোফাইল ছবি সফলভাবে আপডেট হয়েছে'),
                              backgroundColor: AppColors.success,
                            ),
                          );
                        }
                      },
                    ),
                    _ActionOption(
                      icon: Icons.photo_library_rounded,
                      label: 'গ্যালারি',
                      color: AppColors.secondary,
                      onTap: () async {
                        Navigator.pop(ctx);
                        final ok = await ref.read(profileAvatarProvider.notifier).pickFromGallery();
                        if (ok && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('প্রোফাইল ছবি সফলভাবে আপডেট হয়েছে'),
                              backgroundColor: AppColors.success,
                            ),
                          );
                        }
                      },
                    ),
                    _ActionOption(
                      icon: Icons.delete_outline_rounded,
                      label: 'মুছুন',
                      color: AppColors.error,
                      onTap: () {
                        Navigator.pop(ctx);
                        ref.read(profileAvatarProvider.notifier).removeAvatar();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('ছবি মুছে ফেলা হয়েছে')),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ActionOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionOption({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
