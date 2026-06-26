import 'package:flutter/material.dart' hide Notification;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:go_router/go_router.dart';

import 'package:e_book_library/core/network/pagination.dart';
import 'package:e_book_library/core/router/app_routes.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/features/notifications/domain/entities/notification.dart';
import 'package:e_book_library/features/notifications/presentation/providers/notifications_providers.dart';
import 'package:e_book_library/shared/presentation/widgets/category_chip.dart';
import 'package:e_book_library/shared/presentation/widgets/empty_state.dart';
import 'package:e_book_library/shared/presentation/widgets/shimmer_loading.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool _unreadOnly = false;

  Future<void> _onTap(Notification notification) async {
    if (notification.isUnread) {
      try {
        await ref.read(markReadProvider)(notification.id);
      } on Object {
        // swallow; UI will refresh on next interaction
      }
    }

    if (!mounted) return;

    if (!notification.hasAction) return;

    switch (notification.actionType) {
      case 'book':
        context.push(AppRoutes.bookDetail(notification.actionId!));
      case 'borrow':
        context.push(AppRoutes.borrowDetail(notification.actionId!));
      default:
        break;
    }
  }

  Future<void> _onDelete(Notification notification) async {
    await ref.read(deleteNotificationProvider)(notification.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Notification deleted'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'borrow_approved':
      case 'borrow_returned':
        return Icons.check_circle_outline;
      case 'borrow_rejected':
      case 'borrow_overdue':
        return Icons.warning_amber_rounded;
      case 'new_book':
        return Icons.menu_book_outlined;
      case 'review':
        return Icons.rate_review_outlined;
      case 'achievement':
        return Icons.emoji_events_outlined;
      default:
        return Icons.notifications_none;
    }
  }

  Color _colorForType(String type) {
    switch (type) {
      case 'borrow_approved':
      case 'borrow_returned':
        return AppColors.success;
      case 'borrow_rejected':
      case 'borrow_overdue':
        return AppColors.error;
      case 'achievement':
        return AppColors.accentAmber;
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<Paged<Notification>> asyncNotifications =
        ref.watch(notificationsProvider(_unreadOnly));
    final AsyncValue<int> unreadCount = ref.watch(unreadCountProvider);
    final int unread = unreadCount.maybeWhen(
      data: (int v) => v,
      orElse: () => 0,
    );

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
        title: Row(
          children: <Widget>[
            const Text('Notifications', style: AppTypography.titleMd),
            if (unread > 0) ...<Widget>[
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                constraints: const BoxConstraints(minHeight: 20),
                child: Text(
                  unread > 99 ? '99+' : '$unread',
                  style: const TextStyle(
                    color: AppColors.onPrimary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: <Widget>[
          if (unread > 0)
            TextButton(
              onPressed: () => ref.read(markAllReadProvider)(),
              child: const Text(
                'Mark all read',
                style: AppTypography.navLink,
              ),
            ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Wrap(
              spacing: AppSpacing.xs,
              children: <Widget>[
                CategoryChip(
                  label: 'All',
                  selected: !_unreadOnly,
                  onTap: () => setState(() => _unreadOnly = false),
                ),
                CategoryChip(
                  label: 'Unread',
                  selected: _unreadOnly,
                  onTap: () => setState(() => _unreadOnly = true),
                ),
              ],
            ),
          ),
          Expanded(
            child: asyncNotifications.when(
              loading: () => ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                ),
                itemCount: 6,
                separatorBuilder: (BuildContext context, int index) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (BuildContext context, int index) {
                  return const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      ShimmerLoading(width: 40, height: 40),
                      SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            ShimmerLoading(height: 14),
                            SizedBox(height: AppSpacing.xs),
                            ShimmerLoading(width: 200, height: 12),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
              error: (Object error, StackTrace stackTrace) => ErrorStateView(
                title: 'Failed to load notifications',
                message: error.toString(),
                onRetry: () => ref.invalidate(notificationsProvider),
              ),
              data: (Paged<Notification> paged) {
                if (paged.items.isEmpty) {
                  return const EmptyState(
                    icon: Icons.notifications_off,
                    title: 'No notifications',
                    message: "You're all caught up!",
                  );
                }
                return Column(
                  children: <Widget>[
                    if (paged.total > 0)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Showing ${paged.items.length} of ${paged.total}',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.muted,
                            ),
                          ),
                        ),
                      ),
                    Expanded(
                      child: ListView.builder(
                        padding: EdgeInsets.zero,
                        itemCount: paged.items.length,
                        itemBuilder: (BuildContext context, int index) {
                          final Notification notification = paged.items[index];
                          return _NotificationTile(
                            key: ValueKey<String>(notification.id),
                            notification: notification,
                            icon: _iconForType(notification.type),
                            iconColor: _colorForType(notification.type),
                            onTap: () => _onTap(notification),
                            onDelete: () => _onDelete(notification),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    super.key,
    required this.notification,
    required this.icon,
    required this.iconColor,
    required this.onTap,
    required this.onDelete,
  });

  final Notification notification;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Slidable(
      key: ValueKey<String>('slidable-${notification.id}'),
      endActionPane: ActionPane(
        motion: const BehindMotion(),
        extentRatio: 0.25,
        children: <Widget>[
          SlidableAction(
            onPressed: (BuildContext context) => onDelete(),
            backgroundColor: AppColors.error,
            foregroundColor: AppColors.onPrimary,
            icon: Icons.delete,
            label: 'Delete',
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppColors.hairline, width: 1),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            notification.title,
                            style: notification.isUnread
                                ? AppTypography.titleSm
                                : AppTypography.bodyMd,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (notification.isUnread) ...<Widget>[
                          const SizedBox(width: AppSpacing.xs),
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (notification.body != null) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        notification.body!,
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.muted,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (notification.createdAt.isNotEmpty) ...<Widget>[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        notification.createdAt,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.mutedSoft,
                          fontSize: 11,
                        ),
                      ),
                    ],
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
