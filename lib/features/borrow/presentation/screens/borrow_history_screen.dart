import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:intl/intl.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/shared/presentation/widgets/widgets.dart';
import 'package:e_book_library/features/borrow/presentation/providers/borrow_providers.dart';
import 'package:e_book_library/features/borrow/domain/entities/borrow_entity.dart';

/// Screen displaying user's borrow history and active borrows
class BorrowHistoryScreen extends ConsumerStatefulWidget {
  const BorrowHistoryScreen({super.key});

  @override
  ConsumerState<BorrowHistoryScreen> createState() =>
      _BorrowHistoryScreenState();
}

class _BorrowHistoryScreenState extends ConsumerState<BorrowHistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TransparentStatusBarScaffold(
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        title: const Text('My Borrows'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Active'),
            Tab(text: 'History'),
          ],
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_ActiveBorrowsTab(), _HistoryBorrowsTab()],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ACTIVE BORROWS TAB
// ─────────────────────────────────────────────────────────────────────────────

class _ActiveBorrowsTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final borrowsAsync = ref.watch(activeBorrowsProvider);

    return RefreshIndicator(
      onRefresh: () => ref.read(activeBorrowsProvider.notifier).refresh(),
      child: borrowsAsync.when(
        data: (borrows) {
          if (borrows.isEmpty) {
            return _EmptyState(
              icon: PhosphorIcons.books(PhosphorIconsStyle.light),
              message: 'No active borrows',
              subtext: 'Browse the library to find your next read',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: borrows.length,
            itemBuilder: (context, index) {
              final borrow = borrows[index];
              return _BorrowCard(
                    borrow: borrow,
                    onTap: () => _showBorrowDetails(context, borrow),
                  )
                  .animate()
                  .fadeIn(delay: (index * 50).ms)
                  .slideY(begin: 0.1, end: 0);
            },
          );
        },
        loading: () => _LoadingState(),
        error: (error, _) => _ErrorState(
          message: error.toString(),
          onRetry: () => ref.read(activeBorrowsProvider.notifier).refresh(),
        ),
      ),
    );
  }

  void _showBorrowDetails(BuildContext context, borrow) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _BorrowDetailsSheet(borrow: borrow),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// HISTORY TAB
// ─────────────────────────────────────────────────────────────────────────────

class _HistoryBorrowsTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // In production, you'd have a separate provider for history
    // For now, reusing active borrows as demo
    final borrowsAsync = ref.watch(activeBorrowsProvider);

    return borrowsAsync.when(
      data: (borrows) {
        if (borrows.isEmpty) {
          return _EmptyState(
            icon: PhosphorIcons.clockCounterClockwise(PhosphorIconsStyle.light),
            message: 'No borrow history',
            subtext: 'Your returned books will appear here',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: borrows.length,
          itemBuilder: (context, index) {
            final borrow = borrows[index];
            return _BorrowCard(
              borrow: borrow,
              isHistory: true,
              onTap: () => _showBorrowDetails(context, borrow),
            );
          },
        );
      },
      loading: () => _LoadingState(),
      error: (error, _) => _ErrorState(
        message: error.toString(),
        onRetry: () => ref.read(activeBorrowsProvider.notifier).refresh(),
      ),
    );
  }

  void _showBorrowDetails(BuildContext context, borrow) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _BorrowDetailsSheet(borrow: borrow),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// BORROW CARD
// ─────────────────────────────────────────────────────────────────────────────

class _BorrowCard extends StatelessWidget {
  final Borrow borrow;
  final bool isHistory;
  final VoidCallback onTap;

  const _BorrowCard({
    required this.borrow,
    this.isHistory = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final daysRemaining = borrow.daysRemaining;
    final isOverdue = borrow.isOverdue;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: isOverdue
                ? AppColors.error.withValues(alpha: 0.3)
                : theme.dividerColor,
          ),
          boxShadow: AppShadows.sm,
        ),
        child: Row(
          children: [
            // Cover
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: CachedNetworkImage(
                imageUrl: borrow.bookCoverUrl,
                width: 60,
                height: 90,
                fit: BoxFit.cover,
                placeholder: (_, _) => Container(
                  width: 60,
                  height: 90,
                  color: AppColors.primary.withValues(alpha: 0.2),
                ),
                errorWidget: (_, _, _) => Container(
                  width: 60,
                  height: 90,
                  color: AppColors.primary,
                  child: Icon(
                    PhosphorIcons.book(PhosphorIconsStyle.light),
                    color: Colors.white54,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),

            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    borrow.bookTitle,
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.xs),

                  // Author
                  Text(
                    borrow.bookAuthor,
                    style: AppTypography.bodySmall.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  // Status row
                  Row(
                    children: [
                      _buildFormatBadge(borrow.formatType),
                      const SizedBox(width: AppSpacing.sm),
                      if (!isHistory) ...[
                        _buildDueDateBadge(daysRemaining, isOverdue),
                      ] else ...[
                        _buildReturnedBadge(),
                      ],
                    ],
                  ),

                  if (!isHistory && !isOverdue && daysRemaining <= 3) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            PhosphorIcons.warning(PhosphorIconsStyle.regular),
                            size: 12,
                            color: AppColors.warning,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            daysRemaining == 0
                                ? 'Due today'
                                : daysRemaining == 1
                                ? 'Due tomorrow'
                                : '$daysRemaining days left',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.warningDark,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Arrow
            Icon(
              PhosphorIcons.caretRight(PhosphorIconsStyle.bold),
              color: theme.colorScheme.onSurfaceVariant,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormatBadge(String formatType) {
    IconData icon;
    Color color;
    String label;

    switch (formatType.toLowerCase()) {
      case 'physical':
        icon = PhosphorIcons.book(PhosphorIconsStyle.regular);
        color = AppColors.physicalBook;
        label = 'Physical';
        break;
      case 'pdf':
        icon = PhosphorIcons.filePdf(PhosphorIconsStyle.regular);
        color = AppColors.pdfBook;
        label = 'PDF';
        break;
      case 'audiobook':
        icon = PhosphorIcons.headphones(PhosphorIconsStyle.regular);
        color = AppColors.audioBook;
        label = 'Audio';
        break;
      default:
        icon = PhosphorIcons.book(PhosphorIconsStyle.regular);
        color = AppColors.grey600;
        label = formatType;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDueDateBadge(int daysRemaining, bool isOverdue) {
    final formatter = DateFormat('MMM dd');
    final dueDate = formatter.format(
      DateTime.now().add(Duration(days: daysRemaining)),
    );

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: isOverdue
            ? AppColors.error.withValues(alpha: 0.1)
            : AppColors.info.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isOverdue
                ? PhosphorIcons.warningCircle(PhosphorIconsStyle.regular)
                : PhosphorIcons.calendarBlank(PhosphorIconsStyle.regular),
            size: 12,
            color: isOverdue ? AppColors.error : AppColors.info,
          ),
          const SizedBox(width: 3),
          Text(
            isOverdue ? 'Overdue' : dueDate,
            style: AppTypography.caption.copyWith(
              color: isOverdue ? AppColors.error : AppColors.info,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReturnedBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            PhosphorIcons.checkCircle(PhosphorIconsStyle.regular),
            size: 12,
            color: AppColors.success,
          ),
          const SizedBox(width: 3),
          Text(
            'Returned',
            style: AppTypography.caption.copyWith(
              color: AppColors.success,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// BORROW DETAILS SHEET
// ─────────────────────────────────────────────────────────────────────────────

class _BorrowDetailsSheet extends StatelessWidget {
  final Borrow borrow;

  const _BorrowDetailsSheet({required this.borrow});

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
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(
          AppSpacing.lg,
        ).copyWith(bottom: bottomPadding + AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: AppSpacing.lg),
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurfaceVariant.withValues(
                    alpha: 0.3,
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Title
            Text(
              'Borrow Details',
              style: AppTypography.headlineSmall.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Book info
            _DetailRow(
              icon: PhosphorIcons.book(PhosphorIconsStyle.regular),
              label: 'Book',
              value: borrow.bookTitle,
            ),
            const SizedBox(height: AppSpacing.md),
            _DetailRow(
              icon: PhosphorIcons.user(PhosphorIconsStyle.regular),
              label: 'Author',
              value: borrow.bookAuthor,
            ),
            const SizedBox(height: AppSpacing.md),
            _DetailRow(
              icon: PhosphorIcons.calendarBlank(PhosphorIconsStyle.regular),
              label: 'Borrowed',
              value: DateFormat('MMM dd, yyyy').format(borrow.borrowedDate),
            ),
            const SizedBox(height: AppSpacing.md),
            _DetailRow(
              icon: PhosphorIcons.calendarCheck(PhosphorIconsStyle.regular),
              label: 'Due Date',
              value: DateFormat('MMM dd, yyyy').format(borrow.dueDate),
              valueColor: borrow.isOverdue ? AppColors.error : null,
            ),
            const SizedBox(height: AppSpacing.md),
            _DetailRow(
              icon: PhosphorIcons.arrowCounterClockwise(
                PhosphorIconsStyle.regular,
              ),
              label: 'Renewals',
              value: '${borrow.renewalCount ?? 0} of 2',
            ),
            const SizedBox(height: AppSpacing.xl),

            // Actions
            if (!borrow.isOverdue) ...[
              // Renew button (if eligible)
              if (borrow.isRenewable)
                AppButton(
                  text: 'Renew Borrow',
                  icon: PhosphorIcons.arrowCounterClockwise(
                    PhosphorIconsStyle.regular,
                  ),
                  onPressed: () {},
                ),
              const SizedBox(height: AppSpacing.sm),

              // Return button
              AppButton(
                text: 'Return Book',
                variant: AppButtonVariant.outlined,
                onPressed: () {},
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: AppSpacing.md),
        Text(
          '$label:',
          style: AppTypography.bodyMedium.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            value,
            style: AppTypography.bodyMedium.copyWith(
              fontWeight: FontWeight.w500,
              color: valueColor,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// STATES
// ─────────────────────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? subtext;

  const _EmptyState({required this.icon, required this.message, this.subtext});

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
              icon,
              size: 80,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              message,
              style: AppTypography.titleLarge.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            if (subtext != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                subtext!,
                style: AppTypography.bodyMedium.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: 5,
      itemBuilder: (context, index) => BookListTileShimmer(index: index),
    );
  }
}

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
