import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../models/category_model.dart';

class CategoryChip extends StatelessWidget {
  final CategoryModel category;
  final VoidCallback onTap;
  final bool isSelected;

  const CategoryChip({
    super.key,
    required this.category,
    required this.onTap,
    this.isSelected = false,
  });

  IconData _getIcon(String iconName) {
    switch (iconName) {
      case 'electronics':
        return Icons.devices_rounded;
      case 'fashion':
        return Icons.checkroom_rounded;
      case 'grocery':
        return Icons.local_grocery_store_rounded;
      case 'home':
        return Icons.home_rounded;
      case 'beauty':
        return Icons.face_retouching_natural_rounded;
      case 'sports':
        return Icons.sports_basketball_rounded;
      case 'books':
        return Icons.menu_book_rounded;
      case 'toys':
        return Icons.toys_rounded;
      case 'automotive':
        return Icons.directions_car_rounded;
      case 'health':
        return Icons.health_and_safety_rounded;
      default:
        return Icons.category_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isSelected
        ? AppColors.primary
        : (isDark ? AppColors.textHintDark : AppColors.textHintLight);
    final bgColor = isSelected
        ? AppColors.primaryContainer
        : (isDark ? AppColors.cardDark : AppColors.backgroundLight);

    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(right: 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: bgColor,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.primary : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Icon(
                _getIcon(category.iconName),
                size: 28,
                color: color,
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: 64,
              child: Text(
                category.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight:
                      isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isDark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimaryLight,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
