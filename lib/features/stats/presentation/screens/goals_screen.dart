import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/features/stats/domain/entities/reading_goal.dart';
import 'package:e_book_library/features/stats/presentation/providers/stats_providers.dart';
import 'package:e_book_library/features/stats/presentation/screens/create_goal_sheet.dart';
import 'package:e_book_library/shared/presentation/widgets/app_button.dart';
import 'package:e_book_library/shared/presentation/widgets/empty_state.dart';
import 'package:e_book_library/shared/presentation/widgets/progress_bar.dart';
import 'package:e_book_library/shared/presentation/widgets/section_header.dart';
import 'package:e_book_library/shared/presentation/widgets/shimmer_loading.dart';

class GoalsScreen extends ConsumerStatefulWidget {
  const GoalsScreen({super.key});

  @override
  ConsumerState<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends ConsumerState<GoalsScreen> {
  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<ReadingGoal>> asyncGoals = ref.watch(goalsProvider);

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
        title: const Text('Reading Goals', style: AppTypography.titleMd),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const SectionHeader(title: 'Active Goals'),
            asyncGoals.when(
              data: (List<ReadingGoal> goals) {
                if (goals.isEmpty) {
                  return const EmptyState(
                    title: 'No goals yet',
                    message: 'Set a reading goal to track your progress',
                    icon: Icons.flag_outlined,
                  );
                }
                return Column(
                  children: <Widget>[
                    for (final ReadingGoal goal in goals) ...<Widget>[
                      _GoalCard(goal: goal),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                  ],
                );
              },
              loading: () => Column(
                children: <Widget>[
                  for (int i = 0; i < 3; i++) ...<Widget>[
                    const ShimmerLoading(height: 100, borderRadius: 12),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                ],
              ),
              error: (Object error, StackTrace stackTrace) => ErrorStateView(
                title: 'Could not load goals',
                message: error.toString(),
                onRetry: () => ref.invalidate(goalsProvider),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Create New Goal',
              variant: AppButtonVariant.primary,
              expand: true,
              icon: Icons.add,
              onPressed: () => showCreateGoalSheet(context),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.goal});

  final ReadingGoal goal;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(goal.type, style: AppTypography.titleMd),
              ),
              if (goal.isActive)
                const BadgePill(label: 'Active', variant: BadgeVariant.success),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${goal.currentValue} / ${goal.targetValue}',
            style: AppTypography.bodyMd,
          ),
          const SizedBox(height: AppSpacing.xs),
          ProgressBar(
            progress: goal.progress,
            color: AppColors.primary,
            height: 8,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Period: ${goal.periodStart} → ${goal.periodEnd}',
            style: AppTypography.caption.copyWith(
              color: AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}
