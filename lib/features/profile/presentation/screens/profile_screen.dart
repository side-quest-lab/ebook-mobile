import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:e_book_library/core/router/app_routes.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_radii.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/features/auth/domain/entities/auth_state.dart';
import 'package:e_book_library/features/auth/domain/entities/user.dart';
import 'package:e_book_library/features/auth/presentation/providers/auth_provider.dart';
import 'package:e_book_library/features/profile/domain/entities/user_profile.dart';
import 'package:e_book_library/features/profile/presentation/providers/profile_providers.dart';
import 'package:e_book_library/shared/presentation/widgets/app_button.dart';
import 'package:e_book_library/shared/presentation/widgets/avatar.dart';
import 'package:e_book_library/shared/presentation/widgets/badge.dart' as app_badge;
import 'package:e_book_library/shared/presentation/widgets/empty_state.dart';
import 'package:e_book_library/shared/presentation/widgets/section_header.dart';
import 'package:e_book_library/shared/presentation/widgets/shimmer_loading.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<UserProfile> profileAsync = ref.watch(userProfileProvider);
    final AuthState auth =
        ref.watch(authStateProvider).value ?? const AuthInitial();
    final String fallbackName = switch (auth) {
      Authenticated(:final User user) => user.fullName,
      _ => 'Guest',
    };

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: profileAsync.when(
          data: (UserProfile profile) => _ProfileBody(
            profile: profile,
            fallbackName: fallbackName,
          ),
          loading: () => const _ProfileLoading(),
          error: (Object error, StackTrace stackTrace) => ErrorStateView(
            title: 'Could not load profile',
            message: error.toString(),
            onRetry: () => ref.invalidate(userProfileProvider),
          ),
        ),
      ),
    );
  }
}

class _ProfileBody extends ConsumerWidget {
  const _ProfileBody({required this.profile, required this.fallbackName});

  final UserProfile profile;
  final String fallbackName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String displayName = profile.fullName.isNotEmpty
        ? profile.fullName
        : fallbackName;
    final AuthState auth =
        ref.watch(authStateProvider).value ?? const AuthInitial();
    final User? user = switch (auth) {
      Authenticated(:final User user) => user,
      _ => null,
    };

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text('Profile', style: AppTypography.displaySm),
          const SizedBox(height: AppSpacing.lg),
          _ProfileCard(profile: profile, displayName: displayName),
          if (user != null && !user.emailVerified) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            _VerifyEmailBanner(),
          ],
          const SizedBox(height: AppSpacing.lg),
          _StatsGrid(profile: profile),
          const SizedBox(height: AppSpacing.lg),
          const SectionHeader(title: 'Account'),
          const SizedBox(height: AppSpacing.xs),
          _MenuSection(),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Sign out',
            variant: AppButtonVariant.secondary,
            expand: true,
            icon: Icons.logout,
            onPressed: () async {
              await ref.read(authStateProvider.notifier).logout();
              if (context.mounted) context.go(AppRoutes.login);
            },
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}

class _VerifyEmailBanner extends ConsumerStatefulWidget {
  @override
  ConsumerState<_VerifyEmailBanner> createState() =>
      _VerifyEmailBannerState();
}

class _VerifyEmailBannerState extends ConsumerState<_VerifyEmailBanner> {
  bool _sending = false;

  Future<void> _resend() async {
    if (_sending) return;
    setState(() => _sending = true);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(authRepositoryProvider).resendVerification();
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Verification email sent'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } on Object catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text('Failed to send verification: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.1),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(
            Icons.mark_email_unread_outlined,
            color: AppColors.warning,
            size: 22,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Verify your email',
                  style: AppTypography.bodyMd.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Tap the link in your inbox, or resend the verification email.',
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: _sending ? null : _resend,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      _sending ? 'Sending…' : 'Resend verification',
                      style: AppTypography.button.copyWith(
                        color: AppColors.warning,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.profile, required this.displayName});

  final UserProfile profile;
  final String displayName;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppRadii.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Avatar(
                name: displayName,
                imageUrl: profile.avatarUrl,
                size: 64,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (profile.firstName.isNotEmpty ||
                        profile.lastName.isNotEmpty) ...<Widget>[
                      Text(
                        '${profile.firstName} ${profile.lastName}'.trim(),
                        style: AppTypography.titleLg,
                      ),
                      const SizedBox(height: 2),
                    ],
                    const SizedBox(height: 2),
                    Text(
                      profile.email,
                      style: AppTypography.bodySm.copyWith(
                        color: AppColors.muted,
                      ),
                    ),
                    if (profile.tier.isNotEmpty) ...<Widget>[
                      const SizedBox(height: AppSpacing.xs),
                      app_badge.Badge(label: profile.tier),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (profile.bio != null && profile.bio!.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Text(profile.bio!, style: AppTypography.bodySm),
          ],
        ],
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: _StatCard(
                icon: Icons.menu_book,
                value: profile.booksRead.toString(),
                label: 'Books Read',
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _StatCard(
                icon: Icons.local_fire_department,
                value: profile.currentStreak.toString(),
                label: 'Day Streak',
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: <Widget>[
            Expanded(
              child: _StatCard(
                icon: Icons.timer,
                value: profile.totalReadingTimeMinutes.toString(),
                label: 'Total Minutes',
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _StatCard(
                icon: Icons.star,
                value: profile.longestStreak.toString(),
                label: 'Longest Streak',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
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
      child: Row(
        children: <Widget>[
          Icon(icon, color: AppColors.primary, size: 24),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(value, style: AppTypography.titleLg),
                Text(
                  label,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuSection extends StatelessWidget {
  static const List<_MenuItem> _items = <_MenuItem>[
    _MenuItem('Edit Profile', Icons.edit_outlined, AppRoutes.editProfile),
    _MenuItem('Change password', Icons.lock_outline, AppRoutes.changePassword),
    _MenuItem('Notifications', Icons.notifications_outlined, AppRoutes.notificationPreferences),
    _MenuItem('Favorite Genres', Icons.bookmark_outline, AppRoutes.favoriteGenres),
    _MenuItem('Continue Reading', Icons.menu_book_outlined, AppRoutes.continueReading),
    _MenuItem('Borrow History', Icons.history, AppRoutes.borrowHistory),
    _MenuItem('Notifications', Icons.notifications_outlined, AppRoutes.notifications),
    _MenuItem('Borrow Limits', Icons.shield_outlined, AppRoutes.borrowLimits),
    _MenuItem('Achievements', Icons.emoji_events_outlined, AppRoutes.achievements),
    _MenuItem('Reading Goals', Icons.flag_outlined, AppRoutes.goals),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        for (int i = 0; i < _items.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          _MenuRow(item: _items[i]),
        ],
      ],
    );
  }
}

class _MenuItem {
  const _MenuItem(this.title, this.icon, this.route);
  final String title;
  final IconData icon;
  final String route;
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.item});

  final _MenuItem item;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.push(item.route),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: <Widget>[
            Icon(item.icon, color: AppColors.ink, size: 20),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(item.title, style: AppTypography.bodyMd),
            ),
            const Icon(
              Icons.chevron_right,
              color: AppColors.muted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileLoading extends StatelessWidget {
  const _ProfileLoading();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text('Profile', style: AppTypography.displaySm),
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(AppRadii.lg),
            ),
            child: const Row(
              children: <Widget>[
                ShimmerLoading(width: 64, height: 64, borderRadius: 32),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      ShimmerLoading(width: 160, height: 18),
                      SizedBox(height: 8),
                      ShimmerLoading(width: 200, height: 14),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Row(
            children: <Widget>[
              Expanded(child: _StatShimmer()),
              SizedBox(width: AppSpacing.md),
              Expanded(child: _StatShimmer()),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Row(
            children: <Widget>[
              Expanded(child: _StatShimmer()),
              SizedBox(width: AppSpacing.md),
              Expanded(child: _StatShimmer()),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatShimmer extends StatelessWidget {
  const _StatShimmer();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        children: <Widget>[
          ShimmerLoading(width: 24, height: 24, borderRadius: 12),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                ShimmerLoading(width: 40, height: 18),
                SizedBox(height: 6),
                ShimmerLoading(width: 80, height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
