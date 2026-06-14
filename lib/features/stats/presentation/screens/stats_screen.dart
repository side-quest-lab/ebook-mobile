import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:e_book_library/core/router/app_routes.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/features/stats/domain/entities/reading_goal.dart';
import 'package:e_book_library/features/stats/domain/entities/reading_stat.dart';
import 'package:e_book_library/features/stats/presentation/providers/stats_providers.dart';
import 'package:e_book_library/shared/presentation/widgets/category_chip.dart';
import 'package:e_book_library/shared/presentation/widgets/empty_state.dart';
import 'package:e_book_library/shared/presentation/widgets/progress_bar.dart';
import 'package:e_book_library/shared/presentation/widgets/section_header.dart';
import 'package:e_book_library/shared/presentation/widgets/shimmer_loading.dart';

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  String _period = 'week';

  static const List<_PeriodOption> _periods = <_PeriodOption>[
    _PeriodOption('week', 'Week'),
    _PeriodOption('month', 'Month'),
    _PeriodOption('year', 'Year'),
  ];

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<ReadingStat>> statsAsync =
        ref.watch(readingStatsProvider(_period));
    final AsyncValue<List<ReadingGoal>> goalsAsync = ref.watch(goalsProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text('Statistics', style: AppTypography.titleMd),
        actions: <Widget>[
          IconButton(
            icon: const Icon(
              Icons.emoji_events_outlined,
              color: AppColors.ink,
            ),
            onPressed: () => context.push(AppRoutes.achievements),
          ),
          IconButton(
            icon: const Icon(Icons.flag_outlined, color: AppColors.ink),
            onPressed: () => context.push(AppRoutes.goals),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                for (final _PeriodOption option in _periods) ...<Widget>[
                  CategoryChip(
                    label: option.label,
                    selected: _period == option.value,
                    onTap: () => setState(() => _period = option.value),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            statsAsync.when(
              data: (List<ReadingStat> stats) => _StatsContent(
                period: _period,
                stats: stats,
              ),
              loading: () => const ShimmerLoading(height: 240),
              error: (Object error, StackTrace stackTrace) => ErrorStateView(
                title: 'Could not load stats',
                message: error.toString(),
                onRetry: () => ref.invalidate(readingStatsProvider(_period)),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const SectionHeader(
              title: 'Reading Goals',
              action: Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: Text(
                  'View All',
                  style: AppTypography.navLink,
                ),
              ),
            ),
            goalsAsync.when(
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
                  for (int i = 0; i < 2; i++) ...<Widget>[
                    const ShimmerLoading(
                      height: 80,
                      borderRadius: 12,
                    ),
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
          ],
        ),
      ),
    );
  }
}

class _StatsContent extends StatelessWidget {
  const _StatsContent({required this.period, required this.stats});

  final String period;
  final List<ReadingStat> stats;

  int get _totalPages =>
      stats.fold<int>(0, (int sum, ReadingStat s) => sum + s.pagesRead);
  int get _totalMinutes => stats.fold<int>(
        0,
        (int sum, ReadingStat s) => sum + s.readingTimeMinutes,
      );
  int get _totalBooks => stats.fold<int>(
        0,
        (int sum, ReadingStat s) => sum + s.booksCompleted,
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: _SummaryCard(
                icon: Icons.menu_book_outlined,
                value: _totalPages.toString(),
                label: 'Pages Read',
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _SummaryCard(
                icon: Icons.timer_outlined,
                value: _totalMinutes.toString(),
                label: 'Reading Time',
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _SummaryCard(
                icon: Icons.auto_stories_outlined,
                value: _totalBooks.toString(),
                label: 'Books',
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        const SectionHeader(title: 'Reading Activity'),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(12),
          ),
          child: stats.isEmpty
              ? const SizedBox(
                  height: 240,
                  child: Center(
                    child: Text(
                      'No reading activity in this period',
                      style: AppTypography.bodySm,
                    ),
                  ),
                )
              : SizedBox(
                  height: 240,
                  child: BarChart(_buildBarChartData()),
                ),
        ),
      ],
    );
  }

  BarChartData _buildBarChartData() {
    final double maxY = stats
            .map((ReadingStat s) => s.pagesRead.toDouble())
            .fold<double>(0, (double a, double b) => a > b ? a : b) *
        1.25;
    final double chartMaxY = maxY < 4 ? 4 : maxY;

    return BarChartData(
      maxY: chartMaxY,
      alignment: BarChartAlignment.spaceAround,
      barTouchData: BarTouchData(
        touchTooltipData: BarTouchTooltipData(
          getTooltipColor: (BarChartGroupData group) => AppColors.surfaceDark,
          getTooltipItem: (BarChartGroupData group, int groupIndex,
              BarChartRodData rod, int rodIndex) {
            return BarTooltipItem(
              '${rod.toY.toInt()} pages',
              AppTypography.caption.copyWith(color: AppColors.onDark),
            );
          },
        ),
      ),
      titlesData: FlTitlesData(
        show: true,
        topTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 28,
            getTitlesWidget: (double value, TitleMeta meta) {
              final int idx = value.toInt();
              if (idx < 0 || idx >= stats.length) {
                return const SizedBox.shrink();
              }
              final int step = stats.length > 12
                  ? (stats.length / 6).ceil()
                  : stats.length > 6
                      ? 2
                      : 1;
              if (idx % step != 0) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  _bottomLabel(stats[idx].date, period),
                  style: AppTypography.caption.copyWith(
                    color: AppColors.muted,
                    fontSize: 11,
                  ),
                ),
              );
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 32,
            interval: chartMaxY / 4,
            getTitlesWidget: (double value, TitleMeta meta) {
              if (value == 0) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Text(
                  value.toInt().toString(),
                  style: AppTypography.caption.copyWith(
                    color: AppColors.muted,
                    fontSize: 11,
                  ),
                ),
              );
            },
          ),
        ),
      ),
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: chartMaxY / 4,
        getDrawingHorizontalLine: (double value) => const FlLine(
          color: AppColors.hairline,
          strokeWidth: 1,
        ),
      ),
      borderData: FlBorderData(show: false),
      barGroups: <BarChartGroupData>[
        for (int i = 0; i < stats.length; i++)
          BarChartGroupData(
            x: i,
            barRods: <BarChartRodData>[
              BarChartRodData(
                toY: stats[i].pagesRead.toDouble(),
                color: AppColors.primary,
                width: 16,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
            ],
          ),
      ],
    );
  }

  String _bottomLabel(String date, String period) {
    if (date.length >= 10) {
      final String tail = date.substring(5, 10);
      if (period == 'year') {
        return tail.substring(0, 5);
      }
      return tail;
    }
    return date;
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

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
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(height: AppSpacing.xs),
          Text(value, style: AppTypography.titleLg),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: AppColors.muted,
              fontSize: 11,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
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
              Text(
                '${goal.currentValue}/${goal.targetValue}',
                style: AppTypography.bodySm,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ProgressBar(
            progress: goal.progress,
            color: AppColors.primary,
            height: 6,
          ),
        ],
      ),
    );
  }
}

class _PeriodOption {
  const _PeriodOption(this.value, this.label);
  final String value;
  final String label;
}
