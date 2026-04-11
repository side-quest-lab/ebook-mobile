import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:shimmer/shimmer.dart';
import 'package:e_book_library/core/router/app_router.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/core/animations/animation_constants.dart';
import 'package:e_book_library/shared/presentation/widgets/widgets.dart';
import 'package:e_book_library/features/notifications/domain/entities/notification_entity.dart';
import 'package:e_book_library/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:e_book_library/features/notifications/presentation/widgets/notification_item.dart';
import 'package:e_book_library/features/notifications/presentation/widgets/notification_empty_state.dart';

/// Full-page notifications screen
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationsListProvider);
    final unreadCount = ref.watch(unreadNotificationsCountProvider);
    final theme = Theme.of(context);

    return TransparentStatusBarScaffold(
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Notifications',
              style: AppTypography.titleLarge.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (unreadCount > 0)
              Text(
                '$unreadCount unread',
                style: AppTypography.caption.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        scrolledUnderElevation: 1,
        leading: AppIconButton(
          icon: PhosphorIcons.arrowLeft(PhosphorIconsStyle.bold),
          onPressed: () => context.pop(),
        ),
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: () =>
                  ref.read(notificationsListProvider.notifier).markAllRead(),
              child: Text(
                'Mark all read',
                style: AppTypography.labelMedium.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: notificationsAsync.when(
        data: (_) => const _NotificationsBody(),
        loading: () => const _LoadingState(),
        error: (error, _) => _ErrorState(
          message: error.toString(),
          onRetry: () => ref.read(notificationsListProvider.notifier).refresh(),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// BODY — filter chips + grouped list
// ─────────────────────────────────────────────────────────────────────────────

class _NotificationsBody extends ConsumerWidget {
  const _NotificationsBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final grouped = ref.watch(groupedNotificationsProvider);
    final filter = ref.watch(notificationsFilterProvider);
    final unreadCount = ref.watch(unreadNotificationsCountProvider);
    final totalFiltered = ref.watch(filteredNotificationsProvider).length;

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => ref.read(notificationsListProvider.notifier).refresh(),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // Filter chips
          SliverToBoxAdapter(
            child: _FilterChips(
              currentFilter: filter,
              unreadCount: unreadCount,
              onChanged: (f) =>
                  ref.read(notificationsFilterProvider.notifier).setFilter(f),
            ).animate().fadeIn(duration: AppAnimations.durationNormal),
          ),

          // Empty state
          if (totalFiltered == 0)
            SliverFillRemaining(
              hasScrollBody: false,
              child: NotificationEmptyState(filter: filter),
            )
          else
            // Grouped list
            SliverList(
              delegate: SliverChildBuilderDelegate((context, sectionIndex) {
                final entries = grouped.entries.toList();
                final entry = entries[sectionIndex];
                return _NotificationSection(
                  label: entry.key,
                  notifications: entry.value,
                );
              }, childCount: grouped.length),
            ),

          // Bottom padding (clears navigation bar)
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// FILTER CHIPS
// ─────────────────────────────────────────────────────────────────────────────

class _FilterChips extends StatelessWidget {
  final NotificationsFilter currentFilter;
  final int unreadCount;
  final ValueChanged<NotificationsFilter> onChanged;

  const _FilterChips({
    required this.currentFilter,
    required this.unreadCount,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          AppChip(
            label: 'All',
            isSelected: currentFilter == NotificationsFilter.all,
            onTap: () => onChanged(NotificationsFilter.all),
          ),
          const SizedBox(width: AppSpacing.sm),
          AppChip(
            label: unreadCount > 0 ? 'Unread ($unreadCount)' : 'Unread',
            isSelected: currentFilter == NotificationsFilter.unread,
            onTap: () => onChanged(NotificationsFilter.unread),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// DATE GROUP SECTION
// ─────────────────────────────────────────────────────────────────────────────

class _NotificationSection extends ConsumerWidget {
  final String label;
  final List<AppNotification> notifications;

  const _NotificationSection({
    required this.label,
    required this.notifications,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.xs,
          ),
          child: Text(
            label,
            style: AppTypography.labelMedium.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              letterSpacing: 0.8,
            ),
          ),
        ),

        // Notification items
        ...notifications.asMap().entries.map((entry) {
          final index = entry.key;
          final notif = entry.value;

          return Column(
            children: [
              NotificationItem(
                notification: notif,
                index: index,
                onTap: () => _handleTap(context, ref, notif),
                onDismiss: () => ref
                    .read(notificationsListProvider.notifier)
                    .deleteNotification(notif.id),
              ),
              if (index < notifications.length - 1)
                Divider(
                  height: 1,
                  indent: AppSpacing.lg + 44 + AppSpacing.md,
                  endIndent: AppSpacing.lg,
                  color: theme.dividerColor.withValues(alpha: 0.6),
                ),
            ],
          );
        }),
      ],
    );
  }

  void _handleTap(BuildContext context, WidgetRef ref, AppNotification notif) {
    // Mark as read on tap
    if (!notif.isRead) {
      ref.read(notificationsListProvider.notifier).markAsRead(notif.id);
    }

    // Navigate based on notification type and actionId
    _navigate(context, notif);
  }

  void _navigate(BuildContext context, AppNotification notif) {
    final actionId = notif.actionId;

    switch (notif.type) {
      case NotificationType.bookAvailable:
      case NotificationType.newArrival:
      case NotificationType.reservationConfirmed:
        if (actionId != null) {
          // Navigate to book detail when the book feature route exists
          context.push('/books/$actionId');
        }
      case NotificationType.dueSoon:
      case NotificationType.overdue:
        // Navigate to borrow history so the user can act on it
        context.push(AppRoutes.borrowHistory);
      case NotificationType.systemAnnouncement:
        // Announcements have no deep link — show a snackbar
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(notif.title),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
          ),
        );
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SHIMMER LOADING STATE
// ─────────────────────────────────────────────────────────────────────────────

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final baseColor = theme.colorScheme.surfaceContainerHighest;
    final highlightColor = theme.colorScheme.surface;

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      itemCount: 8,
      separatorBuilder: (_, _) => Divider(
        height: 1,
        indent: AppSpacing.lg + 44 + AppSpacing.md,
        endIndent: AppSpacing.lg,
        color: theme.dividerColor.withValues(alpha: 0.6),
      ),
      itemBuilder: (context, index) => Shimmer.fromColors(
        baseColor: baseColor,
        highlightColor: highlightColor,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon placeholder
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: baseColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title row
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 14,
                            decoration: BoxDecoration(
                              color: baseColor,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Container(
                          width: 40,
                          height: 10,
                          decoration: BoxDecoration(
                            color: baseColor,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      height: 11,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: baseColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Container(
                      height: 11,
                      width: 180,
                      decoration: BoxDecoration(
                        color: baseColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ERROR STATE
// ─────────────────────────────────────────────────────────────────────────────

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              PhosphorIcons.warningCircle(PhosphorIconsStyle.regular),
              size: 64,
              color: AppColors.error,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Something went wrong',
              style: AppTypography.titleLarge.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message.replaceAll('Exception: ', ''),
              style: AppTypography.bodyMedium.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              text: 'Try Again',
              icon: PhosphorIcons.arrowCounterClockwise(
                PhosphorIconsStyle.regular,
              ),
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
