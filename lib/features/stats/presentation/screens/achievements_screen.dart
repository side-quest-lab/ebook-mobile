import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/features/stats/domain/entities/achievement.dart';
import 'package:e_book_library/features/stats/presentation/providers/stats_providers.dart';
import 'package:e_book_library/shared/presentation/widgets/empty_state.dart';
import 'package:e_book_library/shared/presentation/widgets/section_header.dart';
import 'package:e_book_library/shared/presentation/widgets/shimmer_loading.dart';

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Achievement>> asyncAchievements =
        ref.watch(achievementsProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.ink),
          onPressed: () => context.pop(),
        ),
        title: const Text('Achievements', style: AppTypography.titleMd),
      ),
      body: asyncAchievements.when(
        data: (List<Achievement> achievements) {
          if (achievements.isEmpty) {
            return const EmptyState(
              title: 'No achievements yet',
              message: 'Keep reading to unlock new achievements',
              icon: Icons.emoji_events_outlined,
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.all(AppSpacing.lg),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: AppSpacing.sm,
              crossAxisSpacing: AppSpacing.sm,
              childAspectRatio: 0.75,
            ),
            itemCount: achievements.length,
            itemBuilder: (BuildContext context, int index) =>
                _AchievementCard(achievement: achievements[index]),
          );
        },
        loading: () => Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: AppSpacing.sm,
              crossAxisSpacing: AppSpacing.sm,
              childAspectRatio: 0.75,
            ),
            itemCount: 9,
            itemBuilder: (BuildContext context, int index) =>
                const ShimmerLoading(borderRadius: 12),
          ),
        ),
        error: (Object error, StackTrace stackTrace) => ErrorStateView(
          title: 'Could not load achievements',
          message: error.toString(),
          onRetry: () => ref.invalidate(achievementsProvider),
        ),
      ),
    );
  }
}

class _AchievementCard extends StatelessWidget {
  const _AchievementCard({required this.achievement});

  final Achievement achievement;

  @override
  Widget build(BuildContext context) {
    final bool unlocked = achievement.unlocked;
    return Opacity(
      opacity: unlocked ? 1.0 : 0.4,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Icon(
              unlocked
                  ? (achievement.iconUrl != null
                      ? Icons.emoji_events
                      : Icons.emoji_events)
                  : Icons.lock_outline,
              color: unlocked ? AppColors.primary : AppColors.muted,
              size: 32,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              unlocked ? achievement.name : 'Locked',
              style: AppTypography.caption,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              unlocked
                  ? (achievement.description ?? '')
                  : '${achievement.threshold} required',
              style: AppTypography.caption.copyWith(
                color: AppColors.muted,
                fontSize: 11,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            if (unlocked)
              const BadgePill(label: 'Unlocked', variant: BadgeVariant.success),
          ],
        ),
      ),
    );
  }
}
