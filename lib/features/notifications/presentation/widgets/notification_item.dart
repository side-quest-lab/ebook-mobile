import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:intl/intl.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/core/animations/animation_constants.dart';
import 'package:e_book_library/features/notifications/domain/entities/notification_entity.dart';

/// Swipeable notification row with type icon, unread dot, and dismiss action
class NotificationItem extends StatelessWidget {
  final AppNotification notification;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  const NotificationItem({
    super.key,
    required this.notification,
    required this.index,
    required this.onTap,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Slidable(
      key: ValueKey(notification.id),
      endActionPane: ActionPane(
        motion: const BehindMotion(),
        extentRatio: 0.22,
        dismissible: DismissiblePane(
          onDismissed: onDismiss,
          closeOnCancel: true,
          confirmDismiss: () async => true,
        ),
        children: [
          SlidableAction(
            onPressed: (_) => onDismiss(),
            backgroundColor: AppColors.error,
            foregroundColor: Colors.white,
            icon: PhosphorIcons.trash(PhosphorIconsStyle.bold),
            label: 'Delete',
            borderRadius: const BorderRadius.horizontal(
              right: Radius.circular(AppRadius.md),
            ),
          ),
        ],
      ),
      child: _NotificationTile(
        notification: notification,
        onTap: onTap,
      )
          .animate(delay: Duration(milliseconds: index * 40))
          .fadeIn(duration: AppAnimations.durationNormal)
          .slideX(begin: 0.05, end: 0, curve: AppAnimations.decelerate),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// TILE
// ─────────────────────────────────────────────────────────────────────────────

class _NotificationTile extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback onTap;

  const _NotificationTile({
    required this.notification,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final typeStyle = _typeStyle(notification.type);
    final isUnread = !notification.isRead;

    return InkWell(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppAnimations.durationFast,
        color: isUnread
            ? theme.colorScheme.primary.withValues(alpha: 0.04)
            : Colors.transparent,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Type icon badge
            _TypeIcon(typeStyle: typeStyle),
            const SizedBox(width: AppSpacing.md),

            // Text content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title row + timestamp
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: AppTypography.titleSmall.copyWith(
                            color: theme.colorScheme.onSurface,
                            fontWeight: isUnread
                                ? FontWeight.w700
                                : FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        _formatTimestamp(notification.createdAt),
                        style: AppTypography.caption.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),

                  // Body text
                  Text(
                    notification.body,
                    style: AppTypography.bodySmall.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.5,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),

            // Unread indicator dot
            if (isUnread)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .scaleXY(
                      begin: 0.85,
                      end: 1.15,
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.easeInOut,
                    ),
              )
            else
              const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }

  String _formatTimestamp(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat('MMM d').format(dt);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// TYPE ICON
// ─────────────────────────────────────────────────────────────────────────────

class _TypeIcon extends StatelessWidget {
  final _NotificationTypeStyle typeStyle;

  const _TypeIcon({required this.typeStyle});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: typeStyle.color.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Icon(
          typeStyle.icon,
          size: 22,
          color: typeStyle.color,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// TYPE STYLE MODEL
// ─────────────────────────────────────────────────────────────────────────────

class _NotificationTypeStyle {
  final IconData icon;
  final Color color;

  const _NotificationTypeStyle({required this.icon, required this.color});
}

_NotificationTypeStyle _typeStyle(NotificationType type) {
  return switch (type) {
    NotificationType.bookAvailable => _NotificationTypeStyle(
        icon: PhosphorIcons.bookOpen(PhosphorIconsStyle.fill),
        color: AppColors.success,
      ),
    NotificationType.dueSoon => _NotificationTypeStyle(
        icon: PhosphorIcons.clockCountdown(PhosphorIconsStyle.fill),
        color: AppColors.warning,
      ),
    NotificationType.overdue => _NotificationTypeStyle(
        icon: PhosphorIcons.warningCircle(PhosphorIconsStyle.fill),
        color: AppColors.error,
      ),
    NotificationType.reservationConfirmed => _NotificationTypeStyle(
        icon: PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
        color: AppColors.info,
      ),
    NotificationType.newArrival => _NotificationTypeStyle(
        icon: PhosphorIcons.sparkle(PhosphorIconsStyle.fill),
        color: AppColors.secondary,
      ),
    NotificationType.systemAnnouncement => _NotificationTypeStyle(
        icon: PhosphorIcons.megaphone(PhosphorIconsStyle.fill),
        color: AppColors.grey600,
      ),
  };
}
