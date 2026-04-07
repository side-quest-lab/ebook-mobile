import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/presentation/widgets/buttons/app_button.dart';
import '../../../../shared/domain/entities/entities.dart' show Book, BookFormat;
import '../../domain/entities/borrow_entity.dart';
import '../providers/borrow_providers.dart';
import '../../../../core/router/app_router.dart';

/// Borrow confirmation dialog
///
/// Shows book details, format selection, due date, and any applicable fees
/// before confirming the borrow action.
class BorrowConfirmationDialog extends ConsumerStatefulWidget {
  final Book book;
  final BookFormat selectedFormat;

  const BorrowConfirmationDialog({
    super.key,
    required this.book,
    required this.selectedFormat,
  });

  @override
  ConsumerState<BorrowConfirmationDialog> createState() =>
      _BorrowConfirmationDialogState();

  /// Show the dialog and return true if confirmed
  static Future<bool?> show(BuildContext context, {
    required Book book,
    required BookFormat format,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => BorrowConfirmationDialog(
        book: book,
        selectedFormat: format,
      ),
    );
  }
}

class _BorrowConfirmationDialogState
    extends ConsumerState<BorrowConfirmationDialog> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.xl),
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              margin: EdgeInsets.only(
                top: AppSpacing.sm,
                bottom: AppSpacing.md,
              ),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header
                    Row(
                      children: [
                        Icon(
                          PhosphorIcons.checkCircle(PhosphorIconsStyle.regular),
                          color: AppColors.success,
                          size: 24,
                        ),
                        SizedBox(width: AppSpacing.sm),
                        Text(
                          'Confirm Borrow',
                          style: AppTypography.headlineSmall.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: AppSpacing.lg),

                    // Book preview card
                    _BookPreviewCard(book: widget.book),
                    SizedBox(height: AppSpacing.lg),

                    // Format badge
                    _FormatBadge(format: widget.selectedFormat),
                    SizedBox(height: AppSpacing.lg),

                    // Due date
                    _DueDateCard(format: widget.selectedFormat),
                    SizedBox(height: AppSpacing.lg),

                    // Borrow limits check
                    BorrowLimitsCheck(
                      format: widget.selectedFormat,
                      onLimitReached: () {
                        HapticFeedback.heavyImpact();
                        // Don't allow borrow if limit reached
                        setState(() {});
                      },
                    ),
                    SizedBox(height: AppSpacing.xl),
                  ],
                ),
              ),
            ),

            // Action buttons
            Container(
              padding: EdgeInsets.all(AppSpacing.lg).copyWith(
                bottom: bottomPadding + AppSpacing.md,
              ),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                border: Border(
                  top: BorderSide(
                    color: theme.dividerColor,
                  ),
                ),
              ),
              child: Column(
                children: [
                  // Primary action
                  AppButton(
                    text: 'Confirm Borrow',
                    icon: _isLoading ? null : _getConfirmIcon(),
                    isLoading: _isLoading,
                    onPressed: _isLoading ? null : _handleConfirm,
                  ),
                  SizedBox(height: AppSpacing.sm),

                  // Cancel
                  AppButton(
                    text: 'Cancel',
                    variant: AppButtonVariant.ghost,
                    onPressed: _isLoading ? null : () => Navigator.pop(context, false),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getConfirmIcon() {
    switch (widget.selectedFormat) {
      case BookFormat.physical:
        return PhosphorIcons.bookOpen(PhosphorIconsStyle.regular);
      case BookFormat.pdf:
        return PhosphorIcons.bookOpenText(PhosphorIconsStyle.regular);
      case BookFormat.audiobook:
        return PhosphorIcons.headphones(PhosphorIconsStyle.regular);
    }
    // Fallback (should never happen)
    return PhosphorIcons.bookOpen(PhosphorIconsStyle.regular);
  }

  Future<void> _handleConfirm() async {
    setState(() => _isLoading = true);

    try {
      await ref.read(borrowBookControllerProvider.notifier).borrowBook(
            bookId: widget.book.id,
            format: widget.selectedFormat,
          );

      if (mounted) {
        // Close the dialog first
        Navigator.pop(context, true);

        // Wait a bit for the state to update
        await Future.delayed(const Duration(milliseconds: 300));

        // Navigate based on format
        if (mounted) {
          _navigateAfterBorrow();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _navigateAfterBorrow() {
    switch (widget.selectedFormat) {
      case BookFormat.physical:
        // For physical books, show QR code success screen
        _showPhysicalBookSuccess();
        break;
      case BookFormat.pdf:
        // Navigate directly to PDF reader
        context.go(
          AppRoutes.reader.replaceFirst(':id', widget.book.id),
          extra: {'book': widget.book},
        );
        break;
      case BookFormat.audiobook:
        // Navigate directly to audio player
        context.go(
          AppRoutes.audio.replaceFirst(':id', widget.book.id),
          extra: {'book': widget.book},
        );
        break;
    }
  }

  Future<void> _showPhysicalBookSuccess() async {
    final borrowAsync = ref.read(borrowBookControllerProvider);

    borrowAsync.when(
      data: (borrow) async {
        if (borrow != null && mounted) {
          await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => _BorrowSuccessScreen(
                borrow: borrow,
                format: widget.selectedFormat,
                onDone: () {
                  // Pop back to book detail screen
                  Navigator.of(context).pop();
                },
              ),
            ),
          );
        }
      },
      loading: () {},
      error: (_, __) {},
    );
  }

}

// ─────────────────────────────────────────────────────────────────────────────
// SUB WIDGETS
// ─────────────────────────────────────────────────────────────────────────────

class _BookPreviewCard extends StatelessWidget {
  final Book book;

  const _BookPreviewCard({required this.book});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          // Cover
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: CachedNetworkImage(
              imageUrl: book.coverUrl,
              width: 60,
              height: 90,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(
                width: 60,
                height: 90,
                color: AppColors.primary.withValues(alpha: 0.2),
              ),
              errorWidget: (_, __, ___) => Container(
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
          SizedBox(width: AppSpacing.md),

          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book.title,
                  style: AppTypography.titleMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: AppSpacing.xs),
                Text(
                  book.author,
                  style: AppTypography.bodyMedium.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Icon(
                      PhosphorIcons.star(PhosphorIconsStyle.fill),
                      size: 14,
                      color: AppColors.accent,
                    ),
                    SizedBox(width: 4),
                    Text(
                      book.rating.toStringAsFixed(1),
                      style: AppTypography.bodySmall.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(width: AppSpacing.sm),
                    Container(
                      width: 3,
                      height: 3,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.onSurfaceVariant,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: AppSpacing.sm),
                    Text(
                      book.publishYear?.toString() ?? 'N/A',
                      style: AppTypography.bodySmall.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FormatBadge extends StatelessWidget {
  final BookFormat format;

  const _FormatBadge({required this.format});

  @override
  Widget build(BuildContext context) {
    final config = _getFormatConfig(format);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: config.color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(
          color: config.color.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            config.icon,
            size: 18,
            color: config.color,
          ),
          SizedBox(width: AppSpacing.sm),
          Text(
            config.label,
            style: AppTypography.labelLarge.copyWith(
              color: config.color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  _FormatConfig _getFormatConfig(BookFormat format) {
    switch (format) {
      case BookFormat.physical:
        return _FormatConfig(
          label: 'Physical Copy',
          icon: PhosphorIcons.book(PhosphorIconsStyle.regular),
          color: AppColors.physicalBook,
        );
      case BookFormat.pdf:
        return _FormatConfig(
          label: 'PDF eBook',
          icon: PhosphorIcons.filePdf(PhosphorIconsStyle.regular),
          color: AppColors.pdfBook,
        );
      case BookFormat.audiobook:
        return _FormatConfig(
          label: 'Audiobook',
          icon: PhosphorIcons.headphones(PhosphorIconsStyle.regular),
          color: AppColors.audioBook,
        );
    }
    // Fallback (should never happen)
    return _FormatConfig(
      label: 'Book',
      icon: PhosphorIcons.book(PhosphorIconsStyle.regular),
      color: AppColors.grey600,
    );
  }
}

class _FormatConfig {
  final String label;
  final IconData icon;
  final Color color;

  _FormatConfig({
    required this.label,
    required this.icon,
    required this.color,
  });
}

class _DueDateCard extends StatelessWidget {
  final BookFormat format;

  const _DueDateCard({required this.format});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dueDate = DateTime.now().add(const Duration(days: 14));
    final formatter = DateFormat('MMM dd, yyyy');

    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.info.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: AppColors.info.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                PhosphorIcons.calendarBlank(PhosphorIconsStyle.regular),
                size: 18,
                color: AppColors.info,
              ),
              SizedBox(width: AppSpacing.sm),
              Text(
                'Due Date',
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.info,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.sm),
          Text(
            formatter.format(dueDate),
            style: AppTypography.titleMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            '14 days from today',
            style: AppTypography.bodySmall.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Icon(
                PhosphorIcons.warning(PhosphorIconsStyle.regular),
                size: 14,
                color: AppColors.warning,
              ),
              SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'Late fees may apply after due date',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.warning,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Borrow limits check widget
class BorrowLimitsCheck extends ConsumerWidget {
  final BookFormat format;
  final VoidCallback onLimitReached;

  const BorrowLimitsCheck({
    super.key,
    required this.format,
    required this.onLimitReached,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final limitsAsync = ref.watch(borrowLimitsProvider);

    return limitsAsync.when(
      data: (limits) {
        final canBorrow = format == BookFormat.physical
            ? limits.canBorrowPhysical
            : limits.canBorrowDigital;

        final remaining = format == BookFormat.physical
            ? limits.remainingPhysicalBorrows
            : limits.remainingDigitalBorrows;

        if (!canBorrow) {
          return _LimitReachedWarning(
            format: format,
            tier: limits.tier,
            onUpgrade: () {},
          );
        }

        return _BorrowLimitsInfo(
          remaining: remaining,
          max: format == BookFormat.physical
              ? limits.maxPhysicalBooks
              : limits.maxDigitalBooks,
        );
      },
      loading: () => Center(
        child: CircularProgressIndicator(),
      ),
      error: (_, __) => SizedBox.shrink(),
    );
  }
}

class _BorrowLimitsInfo extends StatelessWidget {
  final int remaining;
  final int max;

  const _BorrowLimitsInfo({
    required this.remaining,
    required this.max,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: AppColors.success.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Icon(
            PhosphorIcons.checkCircle(PhosphorIconsStyle.regular),
            color: AppColors.success,
            size: 20,
          ),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              '$remaining of $max ${remaining == 1 ? "borrow" : "borrows"} remaining',
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.successDark,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LimitReachedWarning extends StatelessWidget {
  final BookFormat format;
  final MembershipTier tier;
  final VoidCallback onUpgrade;

  const _LimitReachedWarning({
    required this.format,
    required this.tier,
    required this.onUpgrade,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: AppColors.warning.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                PhosphorIcons.warningCircle(PhosphorIconsStyle.regular),
                color: AppColors.warning,
                size: 20,
              ),
              SizedBox(width: AppSpacing.sm),
              Text(
                'Borrow Limit Reached',
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.warningDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.sm),
          Text(
            tier == MembershipTier.free
                ? 'Upgrade to Premium for more borrows'
                : 'Return a book to borrow more',
            style: AppTypography.bodySmall.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (tier == MembershipTier.free) ...[
            SizedBox(height: AppSpacing.sm),
            AppButton(
              text: 'Upgrade to Premium',
              variant: AppButtonVariant.accent,
              size: AppButtonSize.small,
              onPressed: onUpgrade,
            ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SUCCESS SCREEN
// ─────────────────────────────────────────────────────────────────────────────

class _BorrowSuccessScreen extends StatelessWidget {
  final Borrow borrow;
  final BookFormat format;
  final VoidCallback? onDone;

  const _BorrowSuccessScreen({
    required this.borrow,
    required this.format,
    this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primary.withValues(alpha: 0.05),
              theme.scaffoldBackgroundColor,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Success animation
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Success icon
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            PhosphorIcons.check(PhosphorIconsStyle.bold),
                            size: 50,
                            color: AppColors.success,
                          ),
                        ),
                        SizedBox(height: AppSpacing.xl),

                        // Success message
                        Text(
                          'Book Borrowed!',
                          style: AppTypography.headlineMedium.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: AppSpacing.sm),

                        Text(
                          _getSuccessMessage(),
                          style: AppTypography.bodyLarge.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: AppSpacing.xl),

                        // Format-specific action
                        _buildFormatAction(context),
                      ],
                    ),
                  ),
                ),
              ),

              // Bottom action
              Container(
                padding: EdgeInsets.all(AppSpacing.lg).copyWith(
                  bottom: MediaQuery.of(context).padding.bottom + AppSpacing.md,
                ),
                child: AppButton(
                  text: 'Done',
                  onPressed: () {
                    if (onDone != null) {
                      onDone!();
                    } else {
                      // Fallback: pop back to book detail
                      Navigator.of(context).pop();
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getSuccessMessage() {
    switch (format) {
      case BookFormat.physical:
        return 'Show this QR code at the library desk to check out your book.';
      case BookFormat.pdf:
        return 'You can now start reading this book immediately.';
      case BookFormat.audiobook:
        return 'You can now start listening to this audiobook.';
    }
  }

  Widget _buildFormatAction(BuildContext context) {
    switch (format) {
      case BookFormat.physical:
        return _QRCodeSection(qrCodeUrl: borrow.qrCodeUrl);
      case BookFormat.pdf:
        return _ReaderActionSection(
          borrow: borrow,
          onOpenReader: () {
            // Close the success screen and navigate to reader
            Navigator.of(context).pop();
            // Use the root navigator to ensure GoRouter works correctly
            context.go(
              AppRoutes.reader.replaceFirst(':id', borrow.bookId),
            );
          },
        );
      case BookFormat.audiobook:
        return _PlayerActionSection(
          borrow: borrow,
          onStartListening: () {
            // Close the success screen and navigate to audio player
            Navigator.of(context).pop();
            // Use the root navigator to ensure GoRouter works correctly
            context.go(
              AppRoutes.audio.replaceFirst(':id', borrow.bookId),
            );
          },
        );
    }
  }
}

class _QRCodeSection extends StatelessWidget {
  final String? qrCodeUrl;

  const _QRCodeSection({required this.qrCodeUrl});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.md,
      ),
      child: Column(
        children: [
          Text(
            'Checkout QR Code',
            style: AppTypography.titleMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: AppSpacing.md),

          // QR Code placeholder
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              color: AppColors.grey100,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: qrCodeUrl != null
                ? Image.network(
                    qrCodeUrl!,
                    errorBuilder: (_, __, ___) => _buildQRPlaceholder(),
                  )
                : _buildQRPlaceholder(),
          ),

          SizedBox(height: AppSpacing.md),
          Text(
            'Scan at library desk',
            style: AppTypography.bodySmall.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQRPlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            PhosphorIcons.qrCode(PhosphorIconsStyle.light),
            size: 80,
            color: AppColors.grey600,
          ),
          SizedBox(height: AppSpacing.sm),
          Text(
            'QR Code',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.grey600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReaderActionSection extends StatelessWidget {
  final Borrow borrow;
  final VoidCallback onOpenReader;

  const _ReaderActionSection({
    required this.borrow,
    required this.onOpenReader,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppButton(
          text: 'Open Reader',
          icon: PhosphorIcons.bookOpenText(PhosphorIconsStyle.regular),
          onPressed: onOpenReader,
        ),
        SizedBox(height: AppSpacing.md),
        Text(
          'Available until ${DateFormat('MMM dd').format(borrow.dueDate)}',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.grey600,
          ),
        ),
      ],
    );
  }
}

class _PlayerActionSection extends StatelessWidget {
  final Borrow borrow;
  final VoidCallback onStartListening;

  const _PlayerActionSection({
    required this.borrow,
    required this.onStartListening,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Audio player preview
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            color: AppColors.audioBook.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(
            PhosphorIcons.play(PhosphorIconsStyle.fill),
            size: 50,
            color: AppColors.audioBook,
          ),
        ),
        SizedBox(height: AppSpacing.lg),

        AppButton(
          text: 'Start Listening',
          icon: PhosphorIcons.play(PhosphorIconsStyle.fill),
          onPressed: onStartListening,
        ),
        SizedBox(height: AppSpacing.md),
        Text(
          'Available until ${DateFormat('MMM dd').format(borrow.dueDate)}',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.grey600,
          ),
        ),
      ],
    );
  }
}
