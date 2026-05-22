import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/core/animations/animation_constants.dart';
import 'package:e_book_library/features/notifications/presentation/providers/notifications_provider.dart';

/// Contextual empty state — adapts copy to the active filter
class NotificationEmptyState extends StatelessWidget {
  final NotificationsFilter filter;

  const NotificationEmptyState({super.key, required this.filter});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final bool isUnreadFilter = filter == NotificationsFilter.unread;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Animated icon container
            Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isUnreadFilter ? LucideIcons.bellOff : LucideIcons.bell,
                    size: 52,
                    color: theme.colorScheme.primary.withValues(alpha: 0.5),
                  ),
                )
                .animate()
                .fadeIn(duration: AppAnimations.durationNormal)
                .scale(
                  begin: const Offset(0.8, 0.8),
                  curve: AppAnimations.spring,
                ),
            const SizedBox(height: AppSpacing.lg),

            // Title
            Text(
                  isUnreadFilter ? 'All caught up!' : 'No notifications yet',
                  style: AppTypography.titleLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                )
                .animate(delay: const Duration(milliseconds: 100))
                .fadeIn()
                .slideY(begin: 0.2, end: 0),
            const SizedBox(height: AppSpacing.sm),

            // Subtitle
            Text(
                  isUnreadFilter
                      ? "You're up to date. We'll let you know when something needs your attention."
                      : "We'll notify you about due dates, new arrivals, and your reservations.",
                  style: AppTypography.bodyMedium.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                )
                .animate(delay: const Duration(milliseconds: 150))
                .fadeIn()
                .slideY(begin: 0.2, end: 0),
          ],
        ),
      ),
    );
  }
}
