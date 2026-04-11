import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:e_book_library/core/theme/app_colors.dart';
import 'package:e_book_library/core/theme/app_spacing.dart';
import 'package:e_book_library/core/theme/app_typography.dart';
import 'package:e_book_library/core/animations/animation_constants.dart';
import 'package:e_book_library/shared/domain/entities/entities.dart';

/// Modern book card with animations
class BookCard extends StatefulWidget {
  final Book book;
  final VoidCallback? onTap;
  final bool showProgress;
  final bool showStatus;
  final int index;
  final bool compact;

  const BookCard({
    super.key,
    required this.book,
    this.onTap,
    this.showProgress = false,
    this.showStatus = false,
    this.index = 0,
    this.compact = false,
  });

  @override
  State<BookCard> createState() => _BookCardState();
}

class _BookCardState extends State<BookCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) => setState(() => _isPressed = false),
          onTapCancel: () => setState(() => _isPressed = false),
          onTap: widget.onTap,
          child: AnimatedScale(
            scale: _isPressed ? 0.95 : 1.0,
            duration: AppAnimations.durationFast,
            curve: AppAnimations.emphasized,
            child: SizedBox(
              width: 140,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Book Cover
                  _BookCover(
                    bookId: widget.book.id,
                    coverUrl: widget.book.coverUrl,
                    showProgress: widget.showProgress,
                    progress: widget.book.readingProgress ?? 0,
                    status: widget.showStatus ? widget.book.status : null,
                    formats: widget.book.formats,
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  // Title & Author & Rating - flexible to avoid overflow
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title
                        Flexible(
                          child: Text(
                            widget.book.title,
                            style: AppTypography.titleSmall.copyWith(
                              color: theme.colorScheme.onSurface,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),

                        // Author
                        Text(
                          widget.book.author,
                          style: AppTypography.bodySmall.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: AppSpacing.xs),

                        // Rating
                        Row(
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              size: 16,
                              color: AppColors.accent,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                widget.book.rating.toStringAsFixed(1),
                                style: AppTypography.labelSmall.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        )
        .animate(delay: Duration(milliseconds: 50 * widget.index))
        .fadeIn(duration: AppAnimations.durationNormal)
        .slideY(begin: 0.1, end: 0, curve: AppAnimations.decelerate);
  }
}

/// Book cover with shimmer loading and overlays
class _BookCover extends StatelessWidget {
  final String bookId;
  final String coverUrl;
  final bool showProgress;
  final double progress;
  final BookStatus? status;
  final List<BookFormat> formats;

  const _BookCover({
    required this.bookId,
    required this.coverUrl,
    this.showProgress = false,
    this.progress = 0,
    this.status,
    this.formats = const [],
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 0.67, // Standard book ratio
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.md),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Cover image with Hero for smooth navigation animation
              Hero(
                tag: 'book_cover_$bookId',
                child: CachedNetworkImage(
                  imageUrl: coverUrl,
                  fit: BoxFit.cover,
                  placeholder: (_, _) => _ShimmerPlaceholder(),
                  errorWidget: (_, _, _) => _ErrorPlaceholder(),
                ),
              ),

              // Gradient overlay for text
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 50,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black54],
                    ),
                  ),
                ),
              ),

              // Format badges
              if (formats.isNotEmpty)
                Positioned(
                  top: AppSpacing.xs,
                  right: AppSpacing.xs,
                  child: Column(
                    children: formats
                        .map(
                          (f) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: _FormatBadge(format: f),
                          ),
                        )
                        .toList(),
                  ),
                ),

              // Status badge
              if (status != null)
                Positioned(
                  top: AppSpacing.xs,
                  left: AppSpacing.xs,
                  child: _StatusBadge(status: status!),
                ),

              // Progress bar
              if (showProgress && progress > 0)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation(AppColors.accent),
                    minHeight: 3,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShimmerPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ColoredBox(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
        )
        .animate(onPlay: (c) => c.repeat())
        .shimmer(
          duration: const Duration(milliseconds: 1500),
          color: Colors.white24,
        );
  }
}

class _ErrorPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.book_outlined,
          size: 40,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _FormatBadge extends StatelessWidget {
  final BookFormat format;

  const _FormatBadge({required this.format});

  @override
  Widget build(BuildContext context) {
    IconData icon;
    Color color;

    switch (format) {
      case BookFormat.physical:
        icon = Icons.menu_book_rounded;
        color = AppColors.physicalBook;
      case BookFormat.pdf:
        icon = Icons.picture_as_pdf_rounded;
        color = AppColors.pdfBook;
      case BookFormat.audiobook:
        icon = Icons.headphones_rounded;
        color = AppColors.audioBook;
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Icon(icon, size: 14, color: color),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final BookStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;

    switch (status) {
      case BookStatus.available:
        color = AppColors.success;
        label = 'Available';
      case BookStatus.borrowed:
        color = AppColors.info;
        label = 'Borrowed';
      case BookStatus.overdue:
        color = AppColors.error;
        label = 'Overdue';
      case BookStatus.reserved:
        color = AppColors.warning;
        label = 'Reserved';
      case BookStatus.reading:
        color = AppColors.primary;
        label = 'Reading';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: AppTypography.caption.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Horizontal book card for lists
class BookListTile extends StatefulWidget {
  final Book book;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool showProgress;
  final bool showDueDate;
  final int index;

  const BookListTile({
    super.key,
    required this.book,
    this.onTap,
    this.trailing,
    this.showProgress = false,
    this.showDueDate = false,
    this.index = 0,
  });

  @override
  State<BookListTile> createState() => _BookListTileState();
}

class _BookListTileState extends State<BookListTile> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) => setState(() => _isPressed = false),
          onTapCancel: () => setState(() => _isPressed = false),
          onTap: widget.onTap,
          child: AnimatedScale(
            scale: _isPressed ? 0.98 : 1.0,
            duration: AppAnimations.durationFast,
            curve: AppAnimations.emphasized,
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: theme.colorScheme.outlineVariant.withValues(
                    alpha: 0.5,
                  ),
                ),
              ),
              child: Row(
                children: [
                  // Cover with Hero for smooth navigation transition
                  Hero(
                    tag: 'book_cover_${widget.book.id}',
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      child: CachedNetworkImage(
                        imageUrl: widget.book.coverUrl,
                        width: 60,
                        height: 90,
                        fit: BoxFit.cover,
                        placeholder: (_, _) => Container(
                          width: 60,
                          height: 90,
                          color: theme.colorScheme.surfaceContainerHighest,
                        ),
                        errorWidget: (_, _, _) => Container(
                          width: 60,
                          height: 90,
                          color: theme.colorScheme.surfaceContainerHighest,
                          child: const Icon(Icons.book),
                        ),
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
                          widget.book.title,
                          style: AppTypography.titleSmall,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          widget.book.author,
                          style: AppTypography.bodySmall.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),

                        if (widget.showProgress &&
                            widget.book.readingProgress != null) ...[
                          Row(
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(2),
                                  child: LinearProgressIndicator(
                                    value: widget.book.readingProgress,
                                    backgroundColor: theme
                                        .colorScheme
                                        .surfaceContainerHighest,
                                    minHeight: 4,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Text(
                                '${(widget.book.readingProgress! * 100).toInt()}%',
                                style: AppTypography.caption.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ] else
                          Row(
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 14,
                                color: AppColors.accent,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                widget.book.rating.toStringAsFixed(1),
                                style: AppTypography.caption.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              ...widget.book.formats.map(
                                (f) => Padding(
                                  padding: const EdgeInsets.only(right: 4),
                                  child: _FormatBadge(format: f),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),

                  if (widget.trailing != null) widget.trailing!,
                ],
              ),
            ),
          ),
        )
        .animate(delay: Duration(milliseconds: 50 * widget.index))
        .fadeIn(duration: AppAnimations.durationNormal)
        .slideX(begin: 0.05, end: 0, curve: AppAnimations.decelerate);
  }
}
