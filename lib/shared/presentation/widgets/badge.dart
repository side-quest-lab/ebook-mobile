import 'package:flutter/material.dart';

import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_radii.dart';
import 'package:e_book_library/core/theme/app_typography.dart';

enum BadgeVariant { neutral, coral, success, warning }

enum BadgeSize { small, medium }

class Badge extends StatelessWidget {
  const Badge({
    super.key,
    required this.label,
    this.variant = BadgeVariant.neutral,
    this.size = BadgeSize.medium,
  });

  final String label;
  final BadgeVariant variant;
  final BadgeSize size;

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    switch (variant) {
      case BadgeVariant.neutral:
        bg = AppColors.surfaceCard;
        fg = AppColors.ink;
      case BadgeVariant.coral:
        bg = AppColors.primary;
        fg = AppColors.onPrimary;
      case BadgeVariant.success:
        bg = AppColors.success;
        fg = AppColors.onPrimary;
      case BadgeVariant.warning:
        bg = AppColors.warning;
        fg = AppColors.onPrimary;
    }

    final EdgeInsets padding;
    final double fontSize;
    switch (size) {
      case BadgeSize.small:
        padding = const EdgeInsets.symmetric(horizontal: 4, vertical: 2);
        fontSize = 10;
      case BadgeSize.medium:
        padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 4);
        fontSize = 12;
    }

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Text(
        label,
        style: AppTypography.caption.copyWith(
          color: fg,
          fontSize: fontSize,
          letterSpacing: variant == BadgeVariant.coral ? 1.2 : 0,
        ),
      ),
    );
  }
}
