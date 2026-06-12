import 'package:flutter/material.dart';

import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_radii.dart';
import 'package:e_book_library/core/theme/app_typography.dart';

class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color bg = selected ? AppColors.primary : AppColors.surfaceCard;
    final Color fg = selected ? AppColors.onPrimary : AppColors.ink;
    final Color borderColor = selected ? AppColors.primary : AppColors.hairline;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppRadii.pill),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Text(
          label,
          style: AppTypography.bodySm.copyWith(color: fg),
        ),
      ),
    );
  }
}
