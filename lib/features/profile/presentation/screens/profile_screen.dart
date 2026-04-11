import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/core/router/app_router.dart';
import 'package:e_book_library/shared/domain/entities/entities.dart';
import 'package:e_book_library/shared/data/models/mock_data.dart';
import 'package:e_book_library/shared/presentation/widgets/widgets.dart';

/// Profile screen with user info and settings
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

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

          // Profile header
          SliverToBoxAdapter(
            child: _ProfileHeader(
              user: user,
            ).animate().fadeIn().slideY(begin: 0.1, end: 0),
          ),

          // Membership card
          SliverToBoxAdapter(
            child: _MembershipCard(tier: user.tier)
                .animate(delay: const Duration(milliseconds: 100))
                .fadeIn()
                .slideY(begin: 0.1, end: 0),
          ),

          // Quick stats
          SliverToBoxAdapter(
            child: _QuickStats(user: user)
                .animate(delay: const Duration(milliseconds: 150))
                .fadeIn()
                .slideY(begin: 0.1, end: 0),
          ),

          // Menu sections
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
                            value: false,
                            onChanged: (_) {},
                            activeThumbColor: AppColors.primary,
                          ),
                          onTap: () {},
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

          // Sign out button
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

          // Bottom padding
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  void _showSettings(BuildContext context) {
    // Navigate to settings
  }

  void _showSignOutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Handle sign out
            },
            child: const Text(
              'Sign Out',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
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
          // Avatar
          Hero(
            tag: 'profile_avatar',
            child: Container(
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
              child: user.avatarUrl != null
                  ? ClipOval(
                      child: Image.network(
                        user.avatarUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _buildInitials(user),
                      ),
                    )
                  : _buildInitials(user),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),

          // Info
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

          // Edit button
          AppIconButton(
            icon: PhosphorIcons.pencilSimple(PhosphorIconsStyle.regular),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildInitials(User user) {
    return Center(
      child: Text(
        user.initials,
        style: AppTypography.titleLarge.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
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

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: isPremium
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
              )
            : null,
        color: isPremium
            ? null
            : Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: isPremium
            ? [
                BoxShadow(
                  color: const Color(0xFFFFD700).withValues(alpha: 0.3),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          // Badge
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isPremium
                  ? Colors.white.withValues(alpha: 0.3)
                  : AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Center(
              child: Icon(
                isPremium
                    ? PhosphorIcons.crown(PhosphorIconsStyle.fill)
                    : PhosphorIcons.bookOpen(PhosphorIconsStyle.fill),
                size: 24,
                color: isPremium ? Colors.white : AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isPremium ? 'Premium Member' : 'Free Member',
                  style: AppTypography.titleSmall.copyWith(
                    color: isPremium ? Colors.white : null,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isPremium
                      ? 'Enjoy unlimited access to all books'
                      : 'Upgrade to unlock more features',
                  style: AppTypography.bodySmall.copyWith(
                    color: isPremium
                        ? Colors.white.withValues(alpha: 0.9)
                        : Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),

          // Action
          if (!isPremium)
            AppButton(
              text: 'Upgrade',
              size: AppButtonSize.small,
              onPressed: () {},
            ),
        ],
      ),
    );
  }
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
