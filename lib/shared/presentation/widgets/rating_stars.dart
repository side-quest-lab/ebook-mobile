import 'package:flutter/material.dart';

import 'package:e_book_library/core/theme/app_colors.dart';

class RatingStars extends StatelessWidget {
  const RatingStars({
    super.key,
    required this.rating,
    this.size = 14,
    this.color = AppColors.accentAmber,
  });

  final double rating;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final List<IconData> icons = <IconData>[];
    for (int i = 0; i < 5; i++) {
      final double remaining = rating - i;
      if (remaining >= 1) {
        icons.add(Icons.star);
      } else if (remaining >= 0.5) {
        icons.add(Icons.star_half);
      } else {
        icons.add(Icons.star_border);
      }
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: icons
          .map(
            (IconData icon) => Icon(icon, size: size, color: color),
          )
          .toList(),
    );
  }
}
