import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:e_book_library/core/animations/animation_constants.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/shared/data/models/mock_data.dart';
import 'package:e_book_library/shared/presentation/widgets/widgets.dart';
import 'package:e_book_library/features/stats/presentation/widgets/streak_card.dart';
import 'package:e_book_library/features/stats/presentation/widgets/stats_summary.dart';
import 'package:e_book_library/features/stats/presentation/widgets/weekly_chart.dart';
import 'package:e_book_library/features/stats/presentation/widgets/goals_section.dart';
import 'package:e_book_library/features/stats/presentation/widgets/achievements_section.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  String _selectedPeriod = 'Week';
  final List<String> _periods = ['Week', 'Month', 'Year'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = MockData.currentUser;

    return TransparentStatusBarScaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            backgroundColor: theme.scaffoldBackgroundColor,
            elevation: 0,
            title: Text(
              'Reading Stats',
              style: AppTypography.titleLarge.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            actions: [
              AppIconButton(icon: LucideIcons.share2, onPressed: () {}),
              const SizedBox(width: AppSpacing.sm),
            ],
          ),

          SliverToBoxAdapter(
            child: StreakCard(
              streak: user.currentStreak,
            ).animate().fadeIn().slideY(begin: 0.1, end: 0),
          ),

          SliverToBoxAdapter(
            child:
                Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.md,
                      ),
                      child: Row(
                        children: _periods.map((period) {
                          final isSelected = period == _selectedPeriod;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: AppChip(
                                label: period,
                                isSelected: isSelected,
                                onTap: () =>
                                    setState(() => _selectedPeriod = period),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    )
                    .animate(delay: AppAnimations.staggerDelay * 2)
                    .fadeIn()
                    .slideY(begin: 0.1, end: 0),
          ),

          SliverToBoxAdapter(
            child: const StatsSummary()
                .animate(delay: AppAnimations.staggerDelay * 3)
                .fadeIn()
                .slideY(begin: 0.1, end: 0),
          ),

          SliverToBoxAdapter(
            child: const WeeklyChart()
                .animate(delay: AppAnimations.staggerDelay * 4)
                .fadeIn()
                .slideY(begin: 0.1, end: 0),
          ),

          SliverToBoxAdapter(
            child: const GoalsSection()
                .animate(delay: AppAnimations.staggerDelay * 5)
                .fadeIn()
                .slideY(begin: 0.1, end: 0),
          ),

          SliverToBoxAdapter(
            child: const AchievementsSection()
                .animate(delay: AppAnimations.staggerDelay * 6)
                .fadeIn()
                .slideY(begin: 0.1, end: 0),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }
}
