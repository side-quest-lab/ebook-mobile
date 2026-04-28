import 'package:flutter/material.dart';
import 'package:e_book_library/core/theme/app_typography.dart';

class SectionHeader extends StatelessWidget {
  final String title;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData? actionIcon;

  const SectionHeader({
    super.key,
    required this.title,
    this.icon,
    this.actionLabel,
    this.onAction,
    this.actionIcon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(child: _buildTitle(theme)),
        if (actionLabel != null || actionIcon != null)
          TextButton(
            onPressed: onAction,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (actionLabel != null)
                  Text(
                    actionLabel!,
                    style: AppTypography.labelMedium.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                if (actionIcon != null) ...[
                  if (actionLabel != null) const SizedBox(width: 4),
                  Icon(actionIcon, size: 18, color: theme.colorScheme.primary),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildTitle(ThemeData theme) {
    final titleStyle = AppTypography.titleMedium.copyWith(
      color: theme.colorScheme.onSurface,
      fontWeight: FontWeight.w700,
    );

    if (icon == null) {
      return Text(title, style: titleStyle, overflow: TextOverflow.ellipsis);
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            title,
            style: titleStyle,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 4),
        Icon(icon, size: 20, color: theme.colorScheme.onSurface),
      ],
    );
  }
}
