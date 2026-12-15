import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import 'catalog_models.dart';

class BookCover extends StatelessWidget {
  const BookCover({super.key, required this.title, this.coverUrl, this.width});

  final String title;
  final String? coverUrl;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final uri = coverUrl == null ? null : Uri.tryParse(coverUrl!);
    final isHttp =
        uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;

    final cover = AspectRatio(
      aspectRatio: 2 / 3,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: ink.withValues(alpha: 0.14),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: isHttp
              ? Image.network(
                  coverUrl!,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => _FallbackCover(title: title),
                )
              : _FallbackCover(title: title),
        ),
      ),
    );
    return width == null ? cover : SizedBox(width: width, child: cover);
  }
}

class _FallbackCover extends StatelessWidget {
  const _FallbackCover({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xff3c674c), forest],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 5,
            child: ColoredBox(color: Colors.white.withValues(alpha: 0.14)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 12, 8, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 18,
                  height: 2,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      height: 1.22,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class BookCard extends StatelessWidget {
  const BookCard({
    super.key,
    required this.book,
    required this.onTap,
    this.showFormats = true,
  });

  final BookItem book;
  final VoidCallback onTap;
  final bool showFormats;

  @override
  Widget build(BuildContext context) {
    final badge = showFormats && book.formatsSummary.isNotEmpty
        ? book.formatsSummary
        : (book.available ? 'Available' : null);

    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: line.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: ink.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 152,
                child: ColoredBox(
                  color: inset,
                  child: Stack(
                    children: [
                      Center(
                        child: SizedBox(
                          width: 78,
                          child: BookCover(
                            title: book.title,
                            coverUrl: book.coverUrl,
                          ),
                        ),
                      ),
                      if (badge != null)
                        Positioned(
                          top: 10,
                          left: 10,
                          right: 10,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: forest,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                badge,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      book.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: muted,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        if (book.ratingCount > 0) ...[
                          const Icon(
                            Icons.star_rounded,
                            color: starGold,
                            size: 16,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              '${book.rating.toStringAsFixed(1)} (${book.ratingCount})',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: muted,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ] else
                          Expanded(
                            child: Text(
                              book.available ? 'Available' : 'Unavailable',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: muted,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        Container(
                          width: 32,
                          height: 32,
                          decoration: const BoxDecoration(
                            color: forest,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_forward_rounded,
                            color: Colors.white,
                            size: 16,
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
    );
  }
}

class BookGrid extends StatelessWidget {
  const BookGrid({
    super.key,
    required this.books,
    required this.onTap,
    this.showFormats = true,
  });

  final List<BookItem> books;
  final ValueChanged<BookItem> onTap;
  final bool showFormats;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final twoColumns =
          constraints.maxWidth >= 320 &&
          MediaQuery.textScalerOf(context).scale(16) < 22;
      if (!twoColumns) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < books.length; i++) ...[
              BookCard(
                book: books[i],
                showFormats: showFormats,
                onTap: () => onTap(books[i]),
              ),
              if (i < books.length - 1) const SizedBox(height: 12),
            ],
          ],
        );
      }
      return Column(
        children: [
          for (var i = 0; i < books.length; i += 2) ...[
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: BookCard(
                      book: books[i],
                      showFormats: showFormats,
                      onTap: () => onTap(books[i]),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: i + 1 < books.length
                        ? BookCard(
                            book: books[i + 1],
                            showFormats: showFormats,
                            onTap: () => onTap(books[i + 1]),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
            if (i + 2 < books.length) const SizedBox(height: 12),
          ],
        ],
      );
    },
  );
}
