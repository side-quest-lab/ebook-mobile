import 'package:flutter/material.dart';

import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_typography.dart';

class Avatar extends StatelessWidget {
  const Avatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.size = 40,
  });

  final String? imageUrl;
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final double fontSize = size * 0.4;
    final String initial = name.isNotEmpty ? name.characters.first.toUpperCase() : '?';

    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          imageUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (BuildContext context, Object error, StackTrace? stackTrace) {
            return _InitialTile(size: size, fontSize: fontSize, initial: initial);
          },
        ),
      );
    }

    return _InitialTile(size: size, fontSize: fontSize, initial: initial);
  }
}

class _InitialTile extends StatelessWidget {
  const _InitialTile({
    required this.size,
    required this.fontSize,
    required this.initial,
  });

  final double size;
  final double fontSize;
  final String initial;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
      child: Text(
        initial,
        style: AppTypography.bodyMd.copyWith(
          color: AppColors.onPrimary,
          fontSize: fontSize,
          height: 1,
        ),
      ),
    );
  }
}
