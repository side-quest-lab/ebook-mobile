import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:e_book_library/core/animations/animation_constants.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/shared/presentation/widgets/widgets.dart';

class AchievementsSection extends StatelessWidget {
  const AchievementsSection({super.key});

  static const _achievements = [
    (icon: LucideIcons.bookOpen, title: 'Bookworm', unlocked: true),
    (icon: LucideIcons.flame, title: 'On Fire', unlocked: true),
    (icon: LucideIcons.moon, title: 'Night Owl', unlocked: true),
    (icon: LucideIcons.zap, title: 'Speed Reader', unlocked: false),
    (icon: LucideIcons.target, title: 'Goal Getter', unlocked: false),
    (icon: LucideIcons.trophy, title: 'Champion', unlocked: false),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Achievements',
            actionLabel: 'View All',
            onAction: () {},
          ),
          const SizedBox(height: AppSpacing.md),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: AppSpacing.sm,
              mainAxisSpacing: AppSpacing.sm,
              childAspectRatio: 0.9,
            ),
            itemCount: _achievements.length,
            itemBuilder: (context, index) {
              final a = _achievements[index];
              return AchievementBadge(
                icon: a.icon,
                title: a.title,
                isUnlocked: a.unlocked,
                index: index,
              );
            },
          ),
        ],
      ),
    );
  }
}

class AchievementBadge extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isUnlocked;
  final int index;

  const AchievementBadge({
    required this.icon,
    required this.title,
    required this.isUnlocked,
    required this.index,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: isUnlocked
                ? theme.colorScheme.surfaceContainerLow
                : theme.colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.5,
                  ),
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: isUnlocked
                ? Border.all(
                    color: AppColors.accent.withValues(alpha: 0.3),
                    width: 2,
                  )
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child:
                    Icon(
                          icon,
                          size: 28,
                          color: isUnlocked ? AppColors.accent : Colors.grey,
                        )
                        .animate(target: isUnlocked ? 1 : 0)
                        .scale(end: const Offset(1.1, 1.1))
                        .then()
                        .scale(end: const Offset(0.91, 0.91)),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                title,
                style: AppTypography.caption.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isUnlocked
                      ? theme.colorScheme.onSurface
                      : theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (!isUnlocked)
                Icon(
                  LucideIcons.lock,
                  size: 12,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
            ],
          ),
        )
        .animate(delay: AppAnimations.staggerDelay * index)
        .fadeIn()
        .scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1));
  }
}
