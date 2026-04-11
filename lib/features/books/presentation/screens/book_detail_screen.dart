import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/core/animations/animation_constants.dart';
import 'package:e_book_library/shared/domain/entities/entities.dart';
import 'package:e_book_library/shared/data/models/mock_data.dart';
import 'package:e_book_library/shared/presentation/widgets/widgets.dart';
import 'package:e_book_library/features/borrow/presentation/dialogs/borrow_confirmation_dialog.dart';

/// Comprehensive book detail screen.
///
/// Layout:
///   SliverAppBar (collapsible cover + blurred background + Hero)
///   → BookInfo (title, author, year, rating, categories)
///   → FormatSelector (Physical / PDF / Audiobook tabs with availability)
///   → AvailabilityBanner (copies / digital licenses / waitlist)
///   → ActionButtons (Borrow / Read Now / Listen — format-aware)
///   → DescriptionSection (expandable synopsis)
///   → AISummarySection (collapsible, key points)
///   → BookMetadata (ISBN, publisher, language, pages, narrator, shelf)
///   → ReviewsSection (2 preview cards + See All)
///   → SimilarBooks (horizontal scroll)
///   → BottomActionBar (sticky CTA)
class BookDetailScreen extends StatefulWidget {
  final Book book;

  const BookDetailScreen({super.key, required this.book});

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  bool _isDescriptionExpanded = false;
  bool _isAISummaryExpanded = true;
  bool _isFavorited = false;
  int _selectedFormatIndex = 0;

  BookFormat get _selectedFormat => widget.book.formats.isNotEmpty
      ? widget.book.formats[_selectedFormatIndex]
      : BookFormat.physical;

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return TransparentStatusBarScaffold(
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // ── Collapsible cover header ──────────────────────────────
              _BookAppBar(
                book: widget.book,
                isFavorited: _isFavorited,
                onFavoriteToggle: () {
                  HapticFeedback.lightImpact();
                  setState(() => _isFavorited = !_isFavorited);
                },
              ),

              // ── Book title / author / rating / categories ─────────────
              SliverToBoxAdapter(
                child: _BookInfoSection(
                  book: widget.book,
                ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.08, end: 0),
              ),

              // ── Format tabs ───────────────────────────────────────────
              if (widget.book.formats.length > 1)
                SliverToBoxAdapter(
                  child: _FormatSelector(
                    book: widget.book,
                    selectedIndex: _selectedFormatIndex,
                    onFormatSelected: (i) =>
                        setState(() => _selectedFormatIndex = i),
                  ).animate().fadeIn(delay: 250.ms).slideY(begin: 0.08, end: 0),
                ),

              // ── Availability banner ───────────────────────────────────
              SliverToBoxAdapter(
                child: _AvailabilityBanner(
                  book: widget.book,
                  selectedFormat: _selectedFormat,
                ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.08, end: 0),
              ),

              // ── Format-aware action buttons ───────────────────────────
              SliverToBoxAdapter(
                child: _FormatActionButtons(
                  book: widget.book,
                  selectedFormat: _selectedFormat,
                ).animate().fadeIn(delay: 350.ms).slideY(begin: 0.08, end: 0),
              ),

              // ── Description / synopsis ────────────────────────────────
              if (widget.book.description != null)
                SliverToBoxAdapter(
                  child: _DescriptionSection(
                    book: widget.book,
                    isExpanded: _isDescriptionExpanded,
                    onToggle: () => setState(
                      () => _isDescriptionExpanded = !_isDescriptionExpanded,
                    ),
                  ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.08, end: 0),
                ),

              // ── AI summary ────────────────────────────────────────────
              if (widget.book.summary != null)
                SliverToBoxAdapter(
                  child: _AISummarySection(
                    book: widget.book,
                    isExpanded: _isAISummaryExpanded,
                    onToggle: () => setState(
                      () => _isAISummaryExpanded = !_isAISummaryExpanded,
                    ),
                  ).animate().fadeIn(delay: 450.ms).slideY(begin: 0.08, end: 0),
                ),

              // ── Book metadata ─────────────────────────────────────────
              SliverToBoxAdapter(
                child: _BookMetadataSection(
                  book: widget.book,
                ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.08, end: 0),
              ),

              // ── Reviews ───────────────────────────────────────────────
              SliverToBoxAdapter(
                child: _ReviewsSection()
                    .animate()
                    .fadeIn(delay: 550.ms)
                    .slideY(begin: 0.08, end: 0),
              ),

              // ── Similar books ─────────────────────────────────────────
              SliverToBoxAdapter(
                child: _SimilarBooksSection()
                    .animate()
                    .fadeIn(delay: 600.ms)
                    .slideY(begin: 0.08, end: 0),
              ),

              // Space for the sticky bottom bar + safe area
              SliverToBoxAdapter(child: SizedBox(height: 96 + bottomPadding)),
            ],
          ),

          // ── Sticky bottom action bar ───────────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _BottomActionBar(
              book: widget.book,
              selectedFormat: _selectedFormat,
              bottomPadding: bottomPadding,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// COLLAPSIBLE APP BAR
// ─────────────────────────────────────────────────────────────────────────────

class _BookAppBar extends StatelessWidget {
  final Book book;
  final bool isFavorited;
  final VoidCallback onFavoriteToggle;

  const _BookAppBar({
    required this.book,
    required this.isFavorited,
    required this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SliverAppBar(
      expandedHeight: 340,
      pinned: true,
      stretch: true,
      backgroundColor: theme.scaffoldBackgroundColor,
      surfaceTintColor: Colors.transparent,
      // Back button
      leading: _CircleAction(
        icon: Icons.arrow_back_rounded,
        onTap: () => Navigator.of(context).pop(),
      ),
      actions: [
        // Favourite toggle
        _CircleAction(
          icon: isFavorited
              ? PhosphorIcons.heart(PhosphorIconsStyle.fill)
              : PhosphorIcons.heart(PhosphorIconsStyle.regular),
          iconColor: isFavorited ? AppColors.error : Colors.white,
          onTap: onFavoriteToggle,
        ),
        // Share
        _CircleAction(
          icon: PhosphorIcons.shareNetwork(PhosphorIconsStyle.regular),
          onTap: () {},
        ),
        const SizedBox(width: AppSpacing.xs),
      ],
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [
          StretchMode.zoomBackground,
          StretchMode.blurBackground,
        ],
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Blurred background using the book cover
            CachedNetworkImage(
              imageUrl: book.coverUrl,
              fit: BoxFit.cover,
              placeholder: (_, _) => Container(color: AppColors.primary),
              errorWidget: (_, _, _) => Container(color: AppColors.primary),
            ),
            // Heavy blur
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Container(color: Colors.black.withValues(alpha: 0.45)),
            ),
            // Gradient at bottom so content behind AppBar title is legible
            const Align(
              alignment: Alignment.bottomCenter,
              child: _BottomFadeGradient(),
            ),

            // Hero book cover centred
            Positioned.fill(
              child: Center(
                child: Hero(
                  tag: 'book_cover_${book.id}',
                  child: _CoverImage(coverUrl: book.coverUrl),
                ),
              ),
            ),

            // Reading-progress bar (if currently reading)
            if (book.readingProgress != null && book.readingProgress! > 0)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: _ReadingProgressBar(progress: book.readingProgress!),
              ),
          ],
        ),
      ),
    );
  }
}

class _CircleAction extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final VoidCallback onTap;

  const _CircleAction({
    required this.icon,
    this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.full),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.35),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor ?? Colors.white, size: 20),
        ),
      ),
    );
  }
}

class _CoverImage extends StatelessWidget {
  final String coverUrl;

  const _CoverImage({required this.coverUrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 210,
      width: 145,
      margin: const EdgeInsets.only(top: 32),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.md),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: CachedNetworkImage(
          imageUrl: coverUrl,
          fit: BoxFit.cover,
          placeholder: (_, _) =>
              Container(color: AppColors.primary.withValues(alpha: 0.2)),
          errorWidget: (_, _, _) => ColoredBox(
            color: AppColors.primary,
            child: Icon(
              PhosphorIcons.book(PhosphorIconsStyle.light),
              color: Colors.white54,
              size: 48,
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomFadeGradient extends StatelessWidget {
  const _BottomFadeGradient();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Color(0xCC000000)],
        ),
      ),
    );
  }
}

class _ReadingProgressBar extends StatelessWidget {
  final double progress;

  const _ReadingProgressBar({required this.progress});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Reading progress',
                style: AppTypography.caption.copyWith(color: Colors.white70),
              ),
              Text(
                '${(progress * 100).toInt()}%',
                style: AppTypography.caption.copyWith(
                  color: AppColors.accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: Colors.white24,
          valueColor: const AlwaysStoppedAnimation(AppColors.accent),
          minHeight: 3,
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// BOOK INFO (title · author · year · rating · categories)
// ─────────────────────────────────────────────────────────────────────────────

class _BookInfoSection extends StatelessWidget {
  final Book book;

  const _BookInfoSection({required this.book});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            book.title,
            style: AppTypography.headlineSmall.copyWith(
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),

          // Author + published year on the same row
          Row(
            children: [
              Expanded(
                child: Text(
                  'by ${book.author}',
                  style: AppTypography.bodyLarge.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (book.publishYear != null) ...[
                const SizedBox(width: AppSpacing.sm),
                _MetaChip(label: book.publishYear.toString()),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Rating row — wrapped to prevent overflow
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              RatingDisplay(rating: book.rating, showValue: true, size: 18),
              if (book.ratingCount > 0)
                Text(
                  '(${_formatCount(book.ratingCount)} reviews)',
                  style: AppTypography.bodySmall.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              if (book.pageCount != null)
                _MetaChip(
                  icon: PhosphorIcons.fileText(PhosphorIconsStyle.regular),
                  label: '${book.pageCount} pp',
                ),
              if (book.duration != null)
                _MetaChip(
                  icon: PhosphorIcons.clock(PhosphorIconsStyle.regular),
                  label: book.formattedDuration,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Category chips
          if (book.categories.isNotEmpty)
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: book.categories
                  .map((cat) => _CategoryChip(label: cat))
                  .toList(),
            ),
        ],
      ),
    );
  }

  String _formatCount(int count) {
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}k';
    return count.toString();
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;

  const _CategoryChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Text(
        label,
        style: AppTypography.caption.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final String label;
  final IconData? icon;

  const _MetaChip({required this.label, this.icon});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// FORMAT SELECTOR
// ─────────────────────────────────────────────────────────────────────────────

class _FormatSelector extends StatelessWidget {
  final Book book;
  final int selectedIndex;
  final ValueChanged<int> onFormatSelected;

  const _FormatSelector({
    required this.book,
    required this.selectedIndex,
    required this.onFormatSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formats = book.formats;

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: List.generate(formats.length, (index) {
          final format = formats[index];
          final isSelected = index == selectedIndex;

          return Expanded(
            child: GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                onFormatSelected(index);
              },
              child: AnimatedContainer(
                duration: AppAnimations.durationFast,
                curve: AppAnimations.emphasized,
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.sm,
                  horizontal: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? theme.colorScheme.surface
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _formatIcon(format),
                      size: 22,
                      color: isSelected
                          ? _formatColor(format)
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _formatLabel(format),
                      style: AppTypography.caption.copyWith(
                        color: isSelected
                            ? _formatColor(format)
                            : theme.colorScheme.onSurfaceVariant,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatAvailability(book, format),
                      style: AppTypography.caption.copyWith(
                        color: _formatAvailabilityColor(book, format),
                        fontWeight: FontWeight.w500,
                        fontSize: 9,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  IconData _formatIcon(BookFormat format) {
    switch (format) {
      case BookFormat.physical:
        return PhosphorIcons.book(PhosphorIconsStyle.regular);
      case BookFormat.pdf:
        return PhosphorIcons.filePdf(PhosphorIconsStyle.regular);
      case BookFormat.audiobook:
        return PhosphorIcons.headphones(PhosphorIconsStyle.regular);
    }
  }

  Color _formatColor(BookFormat format) {
    switch (format) {
      case BookFormat.physical:
        return AppColors.physicalBook;
      case BookFormat.pdf:
        return AppColors.pdfBook;
      case BookFormat.audiobook:
        return AppColors.audioBook;
    }
  }

  String _formatLabel(BookFormat format) {
    switch (format) {
      case BookFormat.physical:
        return 'Physical';
      case BookFormat.pdf:
        return 'PDF';
      case BookFormat.audiobook:
        return 'Audiobook';
    }
  }

  String _formatAvailability(Book book, BookFormat format) {
    switch (format) {
      case BookFormat.physical:
        if (book.availableCopies == null) return '';
        if (book.availableCopies! > 0) return '${book.availableCopies} avail.';
        return 'Waitlist';
      case BookFormat.pdf:
        return 'Digital';
      case BookFormat.audiobook:
        return 'Stream';
    }
  }

  Color _formatAvailabilityColor(Book book, BookFormat format) {
    if (format == BookFormat.physical) {
      if (book.availableCopies == null || book.availableCopies! <= 0) {
        return AppColors.warning;
      }
      return AppColors.success;
    }
    return AppColors.info;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// AVAILABILITY BANNER
// ─────────────────────────────────────────────────────────────────────────────

class _AvailabilityBanner extends StatelessWidget {
  final Book book;
  final BookFormat selectedFormat;

  const _AvailabilityBanner({required this.book, required this.selectedFormat});

  @override
  Widget build(BuildContext context) {
    final config = _bannerConfig(book, selectedFormat);
    if (config == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: config.color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: config.color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(config.icon, size: 18, color: config.color),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              config.message,
              style: AppTypography.bodySmall.copyWith(
                color: config.color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (config.action != null)
            GestureDetector(
              onTap: () {},
              child: Text(
                config.action!,
                style: AppTypography.labelSmall.copyWith(
                  color: config.color,
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
        ],
      ),
    );
  }

  _BannerConfig? _bannerConfig(Book book, BookFormat format) {
    switch (format) {
      case BookFormat.physical:
        if (book.availableCopies == null) return null;
        if (book.availableCopies! > 0) {
          return _BannerConfig(
            icon: PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
            message:
                '${book.availableCopies} of ${book.totalCopies ?? '?'} copies available',
            color: AppColors.success,
          );
        }
        return _BannerConfig(
          icon: PhosphorIcons.clock(PhosphorIconsStyle.fill),
          message: 'All copies borrowed — join the waitlist',
          color: AppColors.warning,
          action: 'Join Waitlist',
        );
      case BookFormat.pdf:
        return _BannerConfig(
          icon: PhosphorIcons.filePdf(PhosphorIconsStyle.fill),
          message: 'Digital copy — borrow for up to 21 days',
          color: AppColors.pdfBook,
        );
      case BookFormat.audiobook:
        return _BannerConfig(
          icon: PhosphorIcons.headphones(PhosphorIconsStyle.fill),
          message: book.formattedDuration.isNotEmpty
              ? 'Stream audiobook · ${book.formattedDuration}'
              : 'Stream audiobook',
          color: AppColors.audioBook,
        );
    }
  }
}

class _BannerConfig {
  final IconData icon;
  final String message;
  final Color color;
  final String? action;

  const _BannerConfig({
    required this.icon,
    required this.message,
    required this.color,
    this.action,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// FORMAT-AWARE ACTION BUTTONS
// ─────────────────────────────────────────────────────────────────────────────

class _FormatActionButtons extends StatelessWidget {
  final Book book;
  final BookFormat selectedFormat;

  const _FormatActionButtons({
    required this.book,
    required this.selectedFormat,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          // Primary action expands to fill available space
          Expanded(
            child: AppButton(
              text: _primaryLabel(selectedFormat),
              icon: _primaryIcon(selectedFormat),
              onPressed: _isAvailable(book, selectedFormat)
                  ? () => _handlePrimaryAction(context, book, selectedFormat)
                  : null,
              variant: AppButtonVariant.primary,
              size: AppButtonSize.medium,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          // Bookmark
          Semantics(
            label: 'Save to reading list',
            button: true,
            child: AppIconButton(
              icon: PhosphorIcons.bookmarkSimple(PhosphorIconsStyle.regular),
              onPressed: () {},
              backgroundColor: Theme.of(
                context,
              ).colorScheme.surfaceContainerHighest,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          // Download (only for PDF/audio)
          if (selectedFormat != BookFormat.physical)
            Semantics(
              label: 'Download for offline',
              button: true,
              child: AppIconButton(
                icon: PhosphorIcons.downloadSimple(PhosphorIconsStyle.regular),
                onPressed: () {},
                backgroundColor: Theme.of(
                  context,
                ).colorScheme.surfaceContainerHighest,
              ),
            ),
        ],
      ),
    );
  }

  String _primaryLabel(BookFormat format) {
    switch (format) {
      case BookFormat.physical:
        return 'Borrow Book';
      case BookFormat.pdf:
        return 'Read Now';
      case BookFormat.audiobook:
        return 'Listen Now';
    }
  }

  IconData _primaryIcon(BookFormat format) {
    switch (format) {
      case BookFormat.physical:
        return PhosphorIcons.bookOpen(PhosphorIconsStyle.regular);
      case BookFormat.pdf:
        return PhosphorIcons.arrowRight(PhosphorIconsStyle.regular);
      case BookFormat.audiobook:
        return PhosphorIcons.play(PhosphorIconsStyle.fill);
    }
  }

  bool _isAvailable(Book book, BookFormat format) {
    if (format == BookFormat.physical) {
      return book.availableCopies != null && book.availableCopies! > 0;
    }
    // PDF/audio always available digitally
    return true;
  }

  void _handlePrimaryAction(
    BuildContext context,
    Book book,
    BookFormat format,
  ) async {
    HapticFeedback.mediumImpact();

    switch (format) {
      case BookFormat.physical:
        // Show borrow confirmation dialog
        await BorrowConfirmationDialog.show(
          context,
          book: book,
          format: format,
        );
        break;
      case BookFormat.pdf:
        // Check if already borrowed, if not show borrow dialog
        HapticFeedback.lightImpact();
        final pdfUrl = book.pdfUrl ?? 'https://example.com/pdf/${book.id}.pdf';
        context.push('/reader/${book.id}?pdfUrl=$pdfUrl');
        break;
      case BookFormat.audiobook:
        // Check if already borrowed, if not show borrow dialog
        HapticFeedback.lightImpact();
        context.push('/audio/${book.id}');
        break;
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// DESCRIPTION / SYNOPSIS
// ─────────────────────────────────────────────────────────────────────────────

class _DescriptionSection extends StatelessWidget {
  final Book book;
  final bool isExpanded;
  final VoidCallback onToggle;

  const _DescriptionSection({
    required this.book,
    required this.isExpanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (book.description == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle(title: 'Synopsis'),
          const SizedBox(height: AppSpacing.sm),
          AnimatedCrossFade(
            firstChild: Text(
              book.description!,
              style: AppTypography.bodyMedium.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.65,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            secondChild: Text(
              book.description!,
              style: AppTypography.bodyMedium.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.65,
              ),
            ),
            crossFadeState: isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: AppAnimations.durationNormal,
          ),
          const SizedBox(height: AppSpacing.xs),
          GestureDetector(
            onTap: onToggle,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isExpanded ? 'Show less' : 'Read more',
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    isExpanded
                        ? PhosphorIcons.caretUp(PhosphorIconsStyle.bold)
                        : PhosphorIcons.caretDown(PhosphorIconsStyle.bold),
                    size: 14,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// AI SUMMARY
// ─────────────────────────────────────────────────────────────────────────────

class _AISummarySection extends StatelessWidget {
  final Book book;
  final bool isExpanded;
  final VoidCallback onToggle;

  const _AISummarySection({
    required this.book,
    required this.isExpanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (book.summary == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary.withValues(alpha: 0.08),
            AppColors.secondary.withValues(alpha: 0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header — always visible
          InkWell(
            onTap: onToggle,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.lg),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Icon(
                      PhosphorIcons.sparkle(PhosphorIconsStyle.fill),
                      color: AppColors.primary,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'AI Summary',
                              style: AppTypography.titleSmall.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            _BetaBadge(),
                          ],
                        ),
                        Text(
                          'Generated by Claude · Reviewed by librarian',
                          style: AppTypography.caption.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    isExpanded
                        ? PhosphorIcons.caretUp(PhosphorIconsStyle.bold)
                        : PhosphorIcons.caretDown(PhosphorIconsStyle.bold),
                    size: 16,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),

          // Expandable body
          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Divider(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    height: 1,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    book.summary!,
                    style: AppTypography.bodyMedium.copyWith(
                      color: theme.colorScheme.onSurface,
                      height: 1.65,
                    ),
                  ),
                  if (book.keyPoints != null && book.keyPoints!.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Key Takeaways',
                      style: AppTypography.labelLarge.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ...book.keyPoints!.map(
                      (point) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Icon(
                                PhosphorIcons.checkCircle(
                                  PhosphorIconsStyle.fill,
                                ),
                                size: 16,
                                color: AppColors.success,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                point,
                                style: AppTypography.bodySmall.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            crossFadeState: isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: AppAnimations.durationNormal,
          ),
        ],
      ),
    );
  }
}

class _BetaBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      child: Text(
        'Beta',
        style: AppTypography.caption.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 9,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// BOOK METADATA TABLE
// ─────────────────────────────────────────────────────────────────────────────

class _BookMetadataSection extends StatelessWidget {
  final Book book;

  const _BookMetadataSection({required this.book});

  @override
  Widget build(BuildContext context) {
    final rows = _buildRows(book);
    if (rows.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle(title: 'Book Details'),
          const SizedBox(height: AppSpacing.md),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Column(
              children: List.generate(rows.length, (i) {
                final row = rows[i];
                final isLast = i == rows.length - 1;
                return _MetadataRow(
                  icon: row.icon,
                  label: row.label,
                  value: row.value,
                  showDivider: !isLast,
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  List<_MetaRow> _buildRows(Book book) {
    final rows = <_MetaRow>[];

    if (book.publisher != null) {
      rows.add(
        _MetaRow(
          icon: PhosphorIcons.buildings(PhosphorIconsStyle.regular),
          label: 'Publisher',
          value: book.publisher!,
        ),
      );
    }

    if (book.publishYear != null) {
      rows.add(
        _MetaRow(
          icon: PhosphorIcons.calendar(PhosphorIconsStyle.regular),
          label: 'Published',
          value: book.publishYear.toString(),
        ),
      );
    }

    if (book.pageCount != null) {
      rows.add(
        _MetaRow(
          icon: PhosphorIcons.fileText(PhosphorIconsStyle.regular),
          label: 'Pages',
          value: book.pageCount.toString(),
        ),
      );
    }

    if (book.language != null) {
      rows.add(
        _MetaRow(
          icon: PhosphorIcons.translate(PhosphorIconsStyle.regular),
          label: 'Language',
          value: book.language!,
        ),
      );
    }

    if (book.isbn != null) {
      rows.add(
        _MetaRow(
          icon: PhosphorIcons.barcode(PhosphorIconsStyle.regular),
          label: 'ISBN',
          value: book.isbn!,
        ),
      );
    }

    if (book.narrator != null) {
      rows.add(
        _MetaRow(
          icon: PhosphorIcons.microphone(PhosphorIconsStyle.regular),
          label: 'Narrator',
          value: book.narrator!,
        ),
      );
    }

    if (book.fileSize != null) {
      rows.add(
        _MetaRow(
          icon: PhosphorIcons.hardDrive(PhosphorIconsStyle.regular),
          label: 'File size',
          value: book.fileSize!,
        ),
      );
    }

    if (book.shelfLocation != null) {
      rows.add(
        _MetaRow(
          icon: PhosphorIcons.mapPin(PhosphorIconsStyle.regular),
          label: 'Shelf',
          value: book.shelfLocation!,
        ),
      );
    }

    return rows;
  }
}

class _MetaRow {
  final IconData icon;
  final String label;
  final String value;

  const _MetaRow({
    required this.icon,
    required this.label,
    required this.value,
  });
}

class _MetadataRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool showDivider;

  const _MetadataRow({
    required this.icon,
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: AppSpacing.sm),
              SizedBox(
                width: 88,
                child: Text(
                  label,
                  style: AppTypography.bodySmall.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  value,
                  style: AppTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w500,
                    color: theme.colorScheme.onSurface,
                  ),
                  textAlign: TextAlign.end,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            indent: AppSpacing.md,
            endIndent: AppSpacing.md,
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// REVIEWS
// ─────────────────────────────────────────────────────────────────────────────

class _ReviewsSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final reviews = MockData.sampleReviews;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Reviews',
            actionLabel: 'See All',
            onAction: () {},
          ),
          const SizedBox(height: AppSpacing.md),
          // Rating summary row
          _RatingSummaryRow(reviews: reviews),
          const SizedBox(height: AppSpacing.md),
          ...reviews.take(2).map((r) => _ReviewCard(review: r)),
        ],
      ),
    );
  }
}

class _RatingSummaryRow extends StatelessWidget {
  final List<Review> reviews;

  const _RatingSummaryRow({required this.reviews});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (reviews.isEmpty) return const SizedBox.shrink();

    final avg =
        reviews.map((r) => r.rating).reduce((a, b) => a + b) / reviews.length;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                avg.toStringAsFixed(1),
                style: AppTypography.displaySmall.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              RatingDisplay(rating: avg, showValue: false, size: 16),
              const SizedBox(height: 2),
              Text(
                '${reviews.length} reviews',
                style: AppTypography.caption.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              children: [5, 4, 3, 2, 1].map((star) {
                final count = reviews
                    .where((r) => r.rating.round() == star)
                    .length;
                final pct = reviews.isEmpty ? 0.0 : count / reviews.length;
                return _StarBar(star: star, percentage: pct);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _StarBar extends StatelessWidget {
  final int star;
  final double percentage;

  const _StarBar({required this.star, required this.percentage});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text(
            '$star',
            style: AppTypography.caption.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.star_rounded, size: 12, color: AppColors.accent),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: percentage,
                minHeight: 6,
                backgroundColor: theme.colorScheme.outlineVariant.withValues(
                  alpha: 0.4,
                ),
                valueColor: const AlwaysStoppedAnimation(AppColors.accent),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final Review review;

  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              UserAvatar(
                imageUrl: review.userAvatar,
                name: review.userName,
                size: 38,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.userName,
                      style: AppTypography.labelMedium.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Row(
                      children: [
                        RatingDisplay(rating: review.rating, size: 13),
                        const Spacer(),
                        Text(
                          _formatDate(review.date),
                          style: AppTypography.caption.copyWith(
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
          const SizedBox(height: AppSpacing.sm),
          Text(
            review.content,
            style: AppTypography.bodySmall.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.55,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              GestureDetector(
                onTap: () {},
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      PhosphorIcons.thumbsUp(PhosphorIconsStyle.regular),
                      size: 14,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${review.helpfulCount} helpful',
                      style: AppTypography.caption.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inDays < 1) return 'Today';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    if (diff.inDays < 30) return '${diff.inDays ~/ 7}w ago';
    return '${diff.inDays ~/ 30}mo ago';
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SIMILAR BOOKS
// ─────────────────────────────────────────────────────────────────────────────

class _SimilarBooksSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const books = MockData.trendingBooks;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: SectionHeader(
            title: 'Similar Books',
            actionLabel: 'See All',
            onAction: () {},
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          // BookCard compact at width 128: cover (AspectRatio 0.67 → ~191px)
          // + title (2 lines ~34px) + author (~17px) + rating (~16px)
          // + spacing ≈ 272px total. 290 gives safe clearance.
          height: 290,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            physics: const BouncingScrollPhysics(),
            itemCount: books.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (context, index) => SizedBox(
              width: 128,
              child: BookCard(
                book: books[index],
                index: index,
                compact: true,
                onTap: () => context.push('/books/${books[index].id}'),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// STICKY BOTTOM ACTION BAR
// ─────────────────────────────────────────────────────────────────────────────

class _BottomActionBar extends StatelessWidget {
  final Book book;
  final BookFormat selectedFormat;
  final double bottomPadding;

  const _BottomActionBar({
    required this.book,
    required this.selectedFormat,
    required this.bottomPadding,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isAvailable = _isAvailable(book, selectedFormat);

    return Container(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            bottomPadding + AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Row(
            children: [
              // Availability info column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: isAvailable
                                ? AppColors.success
                                : AppColors.warning,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            isAvailable ? 'Available Now' : 'Join Waitlist',
                            style: AppTypography.labelMedium.copyWith(
                              color: isAvailable
                                  ? AppColors.success
                                  : AppColors.warning,
                              fontWeight: FontWeight.w700,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _subtitleText(book, selectedFormat),
                      style: AppTypography.caption.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              // CTA button
              AppButton(
                text: _ctaLabel(selectedFormat, isAvailable),
                icon: _ctaIcon(selectedFormat),
                onPressed: isAvailable
                    ? () => _handlePrimaryAction(context, book, selectedFormat)
                    : null,
                isFullWidth: false,
                size: AppButtonSize.medium,
                variant: isAvailable
                    ? AppButtonVariant.primary
                    : AppButtonVariant.outlined,
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(delay: 400.ms)
        .slideY(begin: 0.5, end: 0, curve: AppAnimations.decelerate);
  }

  bool _isAvailable(Book book, BookFormat format) {
    if (format == BookFormat.physical) {
      return book.availableCopies != null && book.availableCopies! > 0;
    }
    return true;
  }

  String _subtitleText(Book book, BookFormat format) {
    switch (format) {
      case BookFormat.physical:
        if (book.availableCopies != null && book.availableCopies! > 0) {
          return '${book.availableCopies} of ${book.totalCopies ?? '?'} copies';
        }
        return 'All copies currently borrowed';
      case BookFormat.pdf:
        return 'Borrow for up to 21 days';
      case BookFormat.audiobook:
        return book.formattedDuration.isNotEmpty
            ? book.formattedDuration
            : 'Stream anytime';
    }
  }

  void _handlePrimaryAction(
    BuildContext context,
    Book book,
    BookFormat format,
  ) {
    switch (format) {
      case BookFormat.physical:
        // TODO: Navigate to borrow flow
        HapticFeedback.lightImpact();
        break;
      case BookFormat.pdf:
        HapticFeedback.lightImpact();
        final pdfUrl = book.pdfUrl ?? 'https://example.com/pdf/${book.id}.pdf';
        context.push('/reader/${book.id}?pdfUrl=$pdfUrl');
        break;
      case BookFormat.audiobook:
        HapticFeedback.lightImpact();
        context.push('/audio/${book.id}');
        break;
    }
  }

  String _ctaLabel(BookFormat format, bool isAvailable) {
    if (!isAvailable) return 'Waitlist';
    switch (format) {
      case BookFormat.physical:
        return 'Borrow';
      case BookFormat.pdf:
        return 'Read Now';
      case BookFormat.audiobook:
        return 'Listen';
    }
  }

  IconData _ctaIcon(BookFormat format) {
    switch (format) {
      case BookFormat.physical:
        return PhosphorIcons.bookOpen(PhosphorIconsStyle.regular);
      case BookFormat.pdf:
        return PhosphorIcons.arrowRight(PhosphorIconsStyle.regular);
      case BookFormat.audiobook:
        return PhosphorIcons.play(PhosphorIconsStyle.fill);
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SHARED HELPERS
// ─────────────────────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700),
    );
  }
}
