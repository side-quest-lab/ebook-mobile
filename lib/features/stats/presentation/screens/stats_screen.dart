import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/animations/animation_constants.dart';
import '../../../../shared/domain/entities/entities.dart';
import '../../../../shared/data/models/mock_data.dart';
import '../../../../shared/presentation/widgets/widgets.dart';

/// Reading statistics screen with animated charts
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
          // App bar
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
              AppIconButton(
                icon: PhosphorIcons.share(PhosphorIconsStyle.regular),
                onPressed: () {},
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
          ),

          // Streak card
          SliverToBoxAdapter(
            child: _StreakCard(
              streak: user.currentStreak,
            ).animate().fadeIn().slideY(begin: 0.1, end: 0),
          ),

          // Period selector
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
                    .animate(delay: const Duration(milliseconds: 100))
                    .fadeIn()
                    .slideY(begin: 0.1, end: 0),
          ),

          // Stats summary
          SliverToBoxAdapter(
            child: _StatsSummary()
                .animate(delay: const Duration(milliseconds: 150))
                .fadeIn()
                .slideY(begin: 0.1, end: 0),
          ),

          // Weekly chart
          SliverToBoxAdapter(
            child: _WeeklyChart()
                .animate(delay: const Duration(milliseconds: 200))
                .fadeIn()
                .slideY(begin: 0.1, end: 0),
          ),

          // Reading goals
          SliverToBoxAdapter(
            child: _GoalsSection()
                .animate(delay: const Duration(milliseconds: 250))
                .fadeIn()
                .slideY(begin: 0.1, end: 0),
          ),

          // Achievements
          SliverToBoxAdapter(
            child: _AchievementsSection()
                .animate(delay: const Duration(milliseconds: 300))
                .fadeIn()
                .slideY(begin: 0.1, end: 0),
          ),

          // Bottom padding
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }
}

class _StreakCard extends StatelessWidget {
  final int streak;

  const _StreakCard({required this.streak});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(AppSpacing.lg),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFF6B35), Color(0xFFFF8F1C)],
        ),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF6B35).withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          // Flame icon
          Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Center(
                  child: Icon(
                    PhosphorIcons.fire(PhosphorIconsStyle.fill),
                    size: 32,
                    color: Colors.white,
                  ),
                ),
              )
              .animate(
                onComplete: (controller) => controller.repeat(reverse: true),
              )
              .scale(
                begin: const Offset(1, 1),
                end: const Offset(1.1, 1.1),
                duration: const Duration(milliseconds: 600),
              ),
          const SizedBox(width: AppSpacing.lg),

          // Streak info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$streak Day Streak!',
                  style: AppTypography.titleLarge.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Keep reading to maintain your streak',
                  style: AppTypography.bodySmall.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),

          // Calendar indicator
          Column(
            children: List.generate(7, (index) {
              final isActive = index < streak % 7;
              return Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.symmetric(vertical: 2),
                decoration: BoxDecoration(
                  color: isActive
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.3),
                  shape: BoxShape.circle,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _StatsSummary extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = MockData.currentUser;
    final stats = MockData.weeklyStats;
    final totalPages = stats.fold<int>(0, (sum, s) => sum + s.pagesRead);
    final totalTime = stats.fold<Duration>(
      Duration.zero,
      (sum, s) => sum + s.readingTime,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _StatCard(
                icon: PhosphorIcons.book(PhosphorIconsStyle.fill),
                iconColor: AppColors.primary,
                label: 'Books Read',
                value: user.booksRead.toString(),
                suffix: 'total',
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _StatCard(
                icon: PhosphorIcons.fileText(PhosphorIconsStyle.fill),
                iconColor: AppColors.accent,
                label: 'Pages Read',
                value: totalPages.toString(),
                suffix: 'this week',
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _StatCard(
                icon: PhosphorIcons.clock(PhosphorIconsStyle.fill),
                iconColor: AppColors.info,
                label: 'Reading Time',
                value: '${totalTime.inHours}h',
                suffix: 'this week',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final String suffix;

  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(height: AppSpacing.xxs),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: AnimatedCounter(
              value: int.tryParse(value.replaceAll('h', '')) ?? 0,
              style: AppTypography.titleMedium.copyWith(
                fontWeight: FontWeight.w700,
              ),
              suffix: value.contains('h') ? 'h' : '',
            ),
          ),
          Text(
            suffix,
            style: AppTypography.caption.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _WeeklyChart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stats = MockData.weeklyStats;
    final maxPages = stats.fold<int>(0, (max, s) => math.max(max, s.pagesRead));

    return Container(
      margin: const EdgeInsets.all(AppSpacing.lg),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Pages Read',
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                ),
                child: Row(
                  children: [
                    Icon(
                      PhosphorIcons.trendUp(PhosphorIconsStyle.fill),
                      size: 14,
                      color: AppColors.success,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '+23%',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.success,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),

          // Chart
          SizedBox(
            height: 180,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(stats.length, (index) {
                final stat = stats[index];
                final height = maxPages > 0
                    ? (stat.pagesRead / maxPages * 120).clamp(8.0, 120.0)
                    : 8.0;
                final isToday = index == stats.length - 1;
                final dayName = _getDayName(stat.date.weekday);

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // Value label
                        Text(
                          stat.pagesRead > 0 ? '${stat.pagesRead}' : '',
                          style: AppTypography.caption.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),

                        // Bar
                        AnimatedContainer(
                              duration: AppAnimations.durationMedium,
                              height: height,
                              decoration: BoxDecoration(
                                gradient: isToday
                                    ? const LinearGradient(
                                        begin: Alignment.bottomCenter,
                                        end: Alignment.topCenter,
                                        colors: [
                                          AppColors.primary,
                                          AppColors.secondary,
                                        ],
                                      )
                                    : null,
                                color: isToday
                                    ? null
                                    : AppColors.primary.withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.xs,
                                ),
                              ),
                            )
                            .animate(delay: Duration(milliseconds: index * 50))
                            .scaleY(
                              begin: 0,
                              end: 1,
                              alignment: Alignment.bottomCenter,
                              curve: Curves.easeOutBack,
                            ),
                        const SizedBox(height: AppSpacing.sm),

                        // Day label
                        Text(
                          dayName,
                          style: AppTypography.caption.copyWith(
                            color: isToday
                                ? AppColors.primary
                                : theme.colorScheme.onSurfaceVariant,
                            fontWeight: isToday
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  String _getDayName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }
}

class _GoalsSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Reading Goals',
            actionLabel: 'Edit',
            onAction: () {},
          ),
          const SizedBox(height: AppSpacing.md),

          // Daily pages goal
          const _GoalCard(
            title: 'Daily Pages',
            current: 34,
            target: 50,
            unit: 'pages',
            color: AppColors.primary,
          ),
          const SizedBox(height: AppSpacing.md),

          // Weekly books goal
          const _GoalCard(
            title: 'Books This Month',
            current: 3,
            target: 4,
            unit: 'books',
            color: AppColors.accent,
          ),
        ],
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  final String title;
  final int current;
  final int target;
  final String unit;
  final Color color;

  const _GoalCard({
    required this.title,
    required this.current,
    required this.target,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = (current / target).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: AppTypography.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '$current / $target $unit',
                style: AppTypography.bodySmall.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AnimatedProgressBar(progress: progress, color: color, height: 8),
        ],
      ),
    );
  }
}

class _AchievementsSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final achievements = [
      {
        'icon': PhosphorIcons.books(PhosphorIconsStyle.fill),
        'title': 'Bookworm',
        'desc': 'Read 10 books',
        'unlocked': true,
      },
      {
        'icon': PhosphorIcons.fire(PhosphorIconsStyle.fill),
        'title': 'On Fire',
        'desc': '7-day streak',
        'unlocked': true,
      },
      {
        'icon': PhosphorIcons.moon(PhosphorIconsStyle.fill),
        'title': 'Night Owl',
        'desc': 'Read after midnight',
        'unlocked': true,
      },
      {
        'icon': PhosphorIcons.lightning(PhosphorIconsStyle.fill),
        'title': 'Speed Reader',
        'desc': '100 pages in a day',
        'unlocked': false,
      },
      {
        'icon': PhosphorIcons.target(PhosphorIconsStyle.fill),
        'title': 'Goal Getter',
        'desc': 'Complete monthly goal',
        'unlocked': false,
      },
      {
        'icon': PhosphorIcons.trophy(PhosphorIconsStyle.fill),
        'title': 'Champion',
        'desc': 'Read 50 books',
        'unlocked': false,
      },
    ];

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
            itemCount: achievements.length,
            itemBuilder: (context, index) {
              final achievement = achievements[index];
              return _AchievementBadge(
                icon: achievement['icon'] as IconData,
                title: achievement['title'] as String,
                isUnlocked: achievement['unlocked'] as bool,
                index: index,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _AchievementBadge extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isUnlocked;
  final int index;

  const _AchievementBadge({
    required this.icon,
    required this.title,
    required this.isUnlocked,
    required this.index,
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
                  PhosphorIcons.lock(PhosphorIconsStyle.fill),
                  size: 12,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
            ],
          ),
        )
        .animate(delay: Duration(milliseconds: index * 50))
        .fadeIn()
        .scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1));
  }
}
