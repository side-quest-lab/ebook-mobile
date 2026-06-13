import 'package:flutter/material.dart';

import 'package:e_book_library/core/theme/app_colors.dart';

class ProgressBar extends StatelessWidget {
  const ProgressBar({
    super.key,
    required this.progress,
    this.height = 4,
    this.color = AppColors.primary,
    this.backgroundColor = AppColors.hairline,
  });

  final double progress;
  final double height;
  final Color color;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final double clamped = progress.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: SizedBox(
        height: height,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            return Stack(
              children: <Widget>[
                Container(
                  width: constraints.maxWidth,
                  color: backgroundColor,
                ),
                Container(
                  width: constraints.maxWidth * clamped,
                  color: color,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
