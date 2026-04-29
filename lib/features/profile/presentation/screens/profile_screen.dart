import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/core/router/app_router.dart';
import 'package:e_book_library/main.dart';
import 'package:e_book_library/shared/domain/entities/entities.dart';
import 'package:e_book_library/shared/data/models/mock_data.dart';
import 'package:e_book_library/shared/presentation/widgets/widgets.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = MockData.currentUser;
    final themeMode = ref.watch(themeModeProvider);
    final isDarkMode = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            MediaQuery.of(context).platformBrightness == Brightness.dark);

    return TransparentStatusBarScaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            backgroundColor: theme.scaffoldBackgroundColor,
            elevation: 0,
            title: Text(
              'Profile',
              style: AppTypography.titleLarge.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            actions: [
              AppIconButton(
                icon: PhosphorIcons.gear(PhosphorIconsStyle.regular),
                onPressed: () => _showSettings(context),
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
          ),

          SliverToBoxAdapter(
            child: _ProfileHeader(
              user: user,
            ).animate().fadeIn().slideY(begin: 0.1, end: 0),
          ),

          SliverToBoxAdapter(
            child: _MembershipCard(tier: user.tier)
                .animate(delay: const Duration(milliseconds: 100))
                .fadeIn()
                .slideY(begin: 0.1, end: 0),
          ),

          SliverToBoxAdapter(
            child: _QuickStats(user: user)
                .animate(delay: const Duration(milliseconds: 150))
                .fadeIn()
                .slideY(begin: 0.1, end: 0),
          ),

          SliverToBoxAdapter(
            child:
                _MenuSection(
                      title: 'Library',
                      items: [
                        _MenuItem(
                          icon: PhosphorIcons.books(PhosphorIconsStyle.regular),
                          title: 'My Books',
                          subtitle: '47 books',
                          onTap: () {},
                        ),
                        _MenuItem(
                          icon: PhosphorIcons.arrowUUpLeft(
                            PhosphorIconsStyle.regular,
                          ),
                          title: 'My Borrows',
                          subtitle: 'Active borrows & history',
                          onTap: () => context.push(AppRoutes.borrowHistory),
                        ),
                        _MenuItem(
                          icon: PhosphorIcons.heart(PhosphorIconsStyle.regular),
                          title: 'Favorites',
                          subtitle: '12 books',
                          onTap: () {},
                        ),
                        _MenuItem(
                          icon: PhosphorIcons.clockCounterClockwise(
                            PhosphorIconsStyle.regular,
                          ),
                          title: 'Reading History',
                          onTap: () {},
                        ),
                        _MenuItem(
                          icon: PhosphorIcons.bookmarkSimple(
                            PhosphorIconsStyle.regular,
                          ),
                          title: 'Bookmarks',
                          onTap: () {},
                        ),
                      ],
                    )
                    .animate(delay: const Duration(milliseconds: 200))
                    .fadeIn()
                    .slideY(begin: 0.1, end: 0),
          ),

          SliverToBoxAdapter(
            child:
                _MenuSection(
                      title: 'Preferences',
                      items: [
                        _MenuItem(
                          icon: PhosphorIcons.bell(PhosphorIconsStyle.regular),
                          title: 'Notifications',
                          trailing: Switch.adaptive(
                            value: true,
                            onChanged: (_) {},
                            activeThumbColor: AppColors.primary,
                          ),
                          onTap: () {},
                        ),
                        _MenuItem(
                          icon: PhosphorIcons.moon(PhosphorIconsStyle.regular),
                          title: 'Dark Mode',
                          trailing: Switch.adaptive(
                            value: isDarkMode,
                            onChanged: (value) {
                              ref.read(themeModeProvider.notifier).setThemeMode(
                                value ? ThemeMode.dark : ThemeMode.light,
                              );
                            },
                            activeThumbColor: AppColors.primary,
                          ),
                          onTap: () {
                            ref.read(themeModeProvider.notifier).setThemeMode(
                              isDarkMode ? ThemeMode.light : ThemeMode.dark,
                            );
                          },
                        ),
                        _MenuItem(
                          icon: PhosphorIcons.translate(
                            PhosphorIconsStyle.regular,
                          ),
                          title: 'Language',
                          subtitle: 'English',
                          onTap: () {},
                        ),
                      ],
                    )
                    .animate(delay: const Duration(milliseconds: 250))
                    .fadeIn()
                    .slideY(begin: 0.1, end: 0),
          ),

          SliverToBoxAdapter(
            child:
                _MenuSection(
                      title: 'Support',
                      items: [
                        _MenuItem(
                          icon: PhosphorIcons.question(
                            PhosphorIconsStyle.regular,
                          ),
                          title: 'Help Center',
                          onTap: () {},
                        ),
                        _MenuItem(
                          icon: PhosphorIcons.chatCircle(
                            PhosphorIconsStyle.regular,
                          ),
                          title: 'Contact Us',
                          onTap: () {},
                        ),
                        _MenuItem(
                          icon: PhosphorIcons.star(PhosphorIconsStyle.regular),
                          title: 'Rate App',
                          onTap: () {},
                        ),
                        _MenuItem(
                          icon: PhosphorIcons.info(PhosphorIconsStyle.regular),
                          title: 'About',
                          subtitle: 'Version 1.0.0',
                          onTap: () {},
                        ),
                      ],
                    )
                    .animate(delay: const Duration(milliseconds: 300))
                    .fadeIn()
                    .slideY(begin: 0.1, end: 0),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: AppButton(
                text: 'Sign Out',
                variant: AppButtonVariant.outlined,
                onPressed: () => _showSignOutDialog(context),
                isFullWidth: true,
              ),
            ).animate(delay: const Duration(milliseconds: 350)).fadeIn(),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  void _showSettings(BuildContext context) {
  }

  void _showSignOutDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      showDragHandle: false,
      builder: (context) => const _SignOutBottomSheet(),
    );
  }
}

class _SignOutBottomSheet extends StatelessWidget {
  const _SignOutBottomSheet();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.xl),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            bottomPadding + AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  PhosphorIcons.signOut(PhosphorIconsStyle.regular),
                  size: 28,
                  color: AppColors.error,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              Text(
                'Sign Out?',
                style: AppTypography.headlineSmall.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),

              Text(
                'You will need to sign in again to access your library, bookmarks, and reading progress.',
                style: AppTypography.bodyMedium.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),

              AppButton(
                text: 'Sign Out',
                onPressed: () {
                  Navigator.pop(context);
                },
                isFullWidth: true,
              ),
              const SizedBox(height: AppSpacing.sm),

              AppButton(
                text: 'Cancel',
                variant: AppButtonVariant.outlined,
                onPressed: () => Navigator.pop(context),
                isFullWidth: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final User user;

  const _ProfileHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.secondary],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.person,
              size: 40,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: AppSpacing.lg),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: AppTypography.titleLarge.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  style: AppTypography.bodySmall.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: user.favoriteGenres.take(3).map((genre) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                      ),
                      child: Text(
                        genre,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          AppIconButton(
            icon: PhosphorIcons.pencilSimple(PhosphorIconsStyle.regular),
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}

class _MembershipCard extends StatelessWidget {
  final MembershipTier tier;

  const _MembershipCard({required this.tier});

  @override
  Widget build(BuildContext context) {
    final isPremium =
        tier == MembershipTier.premium || tier == MembershipTier.vip;
    final isVip = tier == MembershipTier.vip;
    final now = DateTime.now();
    final renewalDate = now.add(const Duration(days: 30));

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      height: 180,
      decoration: BoxDecoration(
        gradient: _getCardGradient(isPremium, isVip),
        borderRadius: BorderRadius.circular(AppRadius.xxl),
        boxShadow: _getCardShadow(isPremium, isVip),
      ),
      child: Stack(
        children: [
          if (isPremium) _buildCardPattern(context),

          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _getTierIcon(isPremium, isVip),
                            size: 14,
                            color: isPremium ? Colors.white : AppColors.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _getTierName(isPremium, isVip),
                            style: AppTypography.labelSmall.copyWith(
                              color: isPremium
                                  ? Colors.white
                                  : AppColors.primary,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      PhosphorIcons.dotsThree(PhosphorIconsStyle.bold),
                      size: 20,
                      color: isPremium
                          ? Colors.white.withValues(alpha: 0.7)
                          : AppColors.primary.withValues(alpha: 0.7),
                    ),
                  ],
                ),
                const Spacer(),

                Text(
                  _getCardTitle(isPremium, isVip),
                  style: AppTypography.headlineSmall.copyWith(
                    color: isPremium ? Colors.white : AppColors.primary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),

                Text(
                  _getBenefitsText(isPremium, isVip),
                  style: AppTypography.bodySmall.copyWith(
                    color: isPremium
                        ? Colors.white.withValues(alpha: 0.85)
                        : AppColors.primary.withValues(alpha: 0.8),
                  ),
                ),

                const Spacer(),

                Row(
                  children: [
                    _buildStat(
                      context,
                      label: 'Active Since',
                      value: 'Jan 2024',
                      isPremium: isPremium,
                    ),
                    Container(
                      width: 1,
                      height: 24,
                      color: isPremium
                          ? Colors.white.withValues(alpha: 0.2)
                          : AppColors.primary.withValues(alpha: 0.2),
                      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    ),
                    _buildStat(
                      context,
                      label: 'Renews',
                      value: _formatDate(renewalDate),
                      isPremium: isPremium,
                    ),
                    if (!isPremium) ...[
                      Container(
                        width: 1,
                        height: 24,
                        color: AppColors.primary.withValues(alpha: 0.2),
                        margin: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                      ),
                      Expanded(
                        child: AppButton(
                          text: 'Upgrade',
                          size: AppButtonSize.small,
                          variant: AppButtonVariant.primary,
                          onPressed: () {},
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardPattern(BuildContext context) {
    return Positioned.fill(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.xxl),
        child: Opacity(
          opacity: 0.05,
          child: CustomPaint(
            size: Size.infinite,
            painter: _CardPatternPainter(),
          ),
        ),
      ),
    );
  }

  Widget _buildStat(
    BuildContext context, {
    required String label,
    required String value,
    required bool isPremium,
  }) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: AppTypography.titleSmall.copyWith(
              color: isPremium ? Colors.white : AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: isPremium
                  ? Colors.white.withValues(alpha: 0.7)
                  : AppColors.primary.withValues(alpha: 0.7),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  LinearGradient _getCardGradient(bool isPremium, bool isVip) {
    if (isVip) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.primary, AppColors.primaryDark],
      );
    } else if (isPremium) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF5A67D8), Color(0xFF4C51BF)],
      );
    } else {
      return LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppColors.primaryLight.withValues(alpha: 0.15),
          AppColors.primary.withValues(alpha: 0.08),
        ],
      );
    }
  }

  List<BoxShadow> _getCardShadow(bool isPremium, bool isVip) {
    if (isVip) {
      return [
        BoxShadow(
          color: AppColors.primary.withValues(alpha: 0.3),
          blurRadius: 20,
          offset: const Offset(0, 6),
        ),
      ];
    } else if (isPremium) {
      return [
        BoxShadow(
          color: const Color(0xFF5A67D8).withValues(alpha: 0.25),
          blurRadius: 20,
          offset: const Offset(0, 6),
        ),
      ];
    } else {
      return [
        BoxShadow(
          color: AppColors.primary.withValues(alpha: 0.08),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];
    }
  }

  IconData _getTierIcon(bool isPremium, bool isVip) {
    if (isVip) return PhosphorIcons.diamond(PhosphorIconsStyle.fill);
    if (isPremium) return PhosphorIcons.crown(PhosphorIconsStyle.fill);
    return PhosphorIcons.bookOpen(PhosphorIconsStyle.fill);
  }

  String _getTierName(bool isPremium, bool isVip) {
    if (isVip) return 'VIP';
    if (isPremium) return 'PREMIUM';
    return 'FREE';
  }

  String _getCardTitle(bool isPremium, bool isVip) {
    if (isVip) return 'VIP Member';
    if (isPremium) return 'Premium Member';
    return 'Free Member';
  }

  String _getBenefitsText(bool isPremium, bool isVip) {
    if (isVip) return 'Unlimited access • Priority support • Early access';
    if (isPremium) return 'Unlimited access to all books & features';
    return 'Limited access • Upgrade to unlock premium features';
  }

  String _formatDate(DateTime date) {
    return '${date.day} ${_getMonthName(date.month)}';
  }

  String _getMonthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return months[month - 1];
  }
}

class _CardPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    const spacing = 24.0;
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.5, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _QuickStats extends StatelessWidget {
  final User user;

  const _QuickStats({required this.user});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          Expanded(
            child: _QuickStatItem(
              value: '${user.booksRead}',
              label: 'Books Read',
            ),
          ),
          Container(
            width: 1,
            height: 40,
            color: theme.colorScheme.outlineVariant,
          ),
          Expanded(
            child: _QuickStatItem(
              value: '${user.currentStreak}',
              label: 'Day Streak',
            ),
          ),
          Container(
            width: 1,
            height: 40,
            color: theme.colorScheme.outlineVariant,
          ),
          Expanded(
            child: _QuickStatItem(
              value: '${user.totalReadingTime.inHours}h',
              label: 'Total Time',
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickStatItem extends StatelessWidget {
  final String value;
  final String label;

  const _QuickStatItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: AppTypography.titleLarge.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _MenuSection extends StatelessWidget {
  final String title;
  final List<_MenuItem> items;

  const _MenuSection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTypography.labelLarge.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Column(
              children: List.generate(items.length, (index) {
                final item = items[index];
                final isLast = index == items.length - 1;
                return Column(
                  children: [
                    item,
                    if (!isLast)
                      Divider(
                        height: 1,
                        indent: 56,
                        color: theme.colorScheme.outlineVariant.withValues(
                          alpha: 0.5,
                        ),
                      ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(icon, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: AppTypography.bodyMedium.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: AppTypography.bodySmall.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              trailing ??
                  Icon(
                    PhosphorIcons.caretRight(PhosphorIconsStyle.regular),
                    color: theme.colorScheme.onSurfaceVariant,
                    size: 20,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
