import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/messenger_icon.dart';

class HelpSupportSheet extends StatelessWidget {
  const HelpSupportSheet({super.key});

  static void show(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => const HelpSupportSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DraggableScrollableSheet(
      initialChildSize: 0.8,
      minChildSize: 0.5,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            // Drag handle
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 14),

            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.headset_mic_rounded,
                      color: AppColors.primary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'সাহায্য ও সহায়তা',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'আপনার যে কোনো সমস্যায় আমরা আছি পাশে',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textHintLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),
            Divider(
              height: 1,
              color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
            ),

            // Body list
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.all(20),
                children: [
                  // Contact Options Cards
                  Text(
                    'যোগাযোগের মাধ্যম',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 12),

                  _ContactCard(
                    customIcon: const MessengerIcon(
                      size: 24,
                      color: AppColors.primary,
                      useGradient: false,
                    ),
                    title: 'লাইভ চ্যাট সাপোর্ট',
                    subtitle: 'আমাদের সাপোর্ট প্রতিনিধির সাথে সরাসরি কথা বলুন',
                    color: AppColors.primary,
                    actionText: 'চ্যাট শুরু করুন',
                    onTap: () {
                      Navigator.pop(context);
                      context.push(AppRoutes.messages);
                    },
                  ),

                  const SizedBox(height: 10),

                  _ContactCard(
                    icon: Icons.phone_in_talk_rounded,
                    title: 'কাস্টমার কেয়ার হটলাইন',
                    subtitle: '০৯৬১২-৩৪৫৬৭৮ (সকাল ৯টা - রাত ১০টা)',
                    color: AppColors.success,
                    actionText: 'নম্বর কপি করুন',
                    onTap: () {
                      Clipboard.setData(const ClipboardData(text: '09612345678'));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('হটলাইন নম্বর ক্লিপবোর্ডে কপি করা হয়েছে'),
                          behavior: SnackBarBehavior.floating,
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 10),

                  _ContactCard(
                    icon: Icons.mail_outline_rounded,
                    title: 'ইমেইল সহায়তা',
                    subtitle: 'support@bazario.com',
                    color: AppColors.info,
                    actionText: 'ইমেইল কপি করুন',
                    onTap: () {
                      Clipboard.setData(
                          const ClipboardData(text: 'support@bazario.com'));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('ইমেইল অ্যাড্রেস ক্লিপবোর্ডে কপি করা হয়েছে'),
                          behavior: SnackBarBehavior.floating,
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  // FAQ Section
                  Text(
                    'সাধারণ জিজ্ঞাসা (FAQ)',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 12),

                  _FaqTile(
                    question: 'অর্ডার কিভাবে ট্র্যাক করব?',
                    answer:
                        'নিচের মেনুবার থেকে "অর্ডার" ট্যাবে গিয়ে আপনার যেকোনো অর্ডারে ট্যাপ করে বর্তমান ডেলিভারি স্ট্যাটাস দেখতে পারবেন।',
                    isDark: isDark,
                  ),
                  _FaqTile(
                    question: 'ডেলিভারি হতে কতদিন সময় লাগে?',
                    answer:
                        'ঢাকা মেট্রোপলিটন এলাকার ভেতরে ২৪ থেকে ৪৮ ঘণ্টার মধ্যে এবং ঢাকার বাইরে ৩ থেকে ৫ কার্যদিবসের মধ্যে ডেলিভারি দেওয়া হয়।',
                    isDark: isDark,
                  ),
                  _FaqTile(
                    question: 'পণ্য ফেরত (রিটার্ন) বা রিফান্ড নিয়ম কী?',
                    answer:
                        'পণ্য গ্রহণের ৭ দিনের মধ্যে কোনো ত্রুটি থাকলে অথবা ভুল পণ্য পেলে আপনি সরাসরি কাস্টমার কেয়ারে যোগাযোগ করে রিটার্ন বা রিফান্ড আবেদন করতে পারেন।',
                    isDark: isDark,
                  ),
                  _FaqTile(
                    question: 'কী কী মাধ্যমে পেমেন্ট করা যায়?',
                    answer:
                        'আমরা ক্যাশ অন ডেলিভারি (COD) ছাড়াও বিকাশ, নগদ, রকেট ও ভিসা/মাস্টারকার্ডের মাধ্যমে অনলাইন পেমেন্ট গ্রহণ করি।',
                    isDark: isDark,
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ContactCard extends StatelessWidget {
  final IconData? icon;
  final Widget? customIcon;
  final String title;
  final String subtitle;
  final Color color;
  final String actionText;
  final VoidCallback onTap;

  const _ContactCard({
    this.icon,
    this.customIcon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.actionText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: customIcon ?? Icon(icon, color: color, size: 22),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                ),
                const SizedBox(height: 2),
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
          const SizedBox(width: 8),
          TextButton(
            onPressed: onTap,
            style: TextButton.styleFrom(
              foregroundColor: color,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              actionText,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FaqTile extends StatelessWidget {
  final String question;
  final String answer;
  final bool isDark;

  const _FaqTile({
    required this.question,
    required this.answer,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
        ),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          dense: true,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          collapsedShape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          title: Text(
            question,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
            ),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                answer,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.5,
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
