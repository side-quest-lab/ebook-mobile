import 'package:material_ui/material_ui.dart';

import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/request_error.dart';
import 'book_cover.dart';
import 'catalog_api.dart';
import 'catalog_models.dart';

class BookDetailsScreen extends StatefulWidget {
  const BookDetailsScreen({
    super.key,
    required this.api,
    required this.bookId,
    this.initialBook,
  });

  final CatalogApi api;
  final String bookId;
  final BookItem? initialBook;

  static void open(
    BuildContext context, {
    required CatalogApi api,
    required String bookId,
    BookItem? initialBook,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BookDetailsScreen(
          api: api,
          bookId: bookId,
          initialBook: initialBook,
        ),
      ),
    );
  }

  @override
  State<BookDetailsScreen> createState() => _BookDetailsScreenState();
}

class _BookDetailsScreenState extends State<BookDetailsScreen> {
  BookDetail? _detail;
  List<BookReview> _reviews = const [];
  List<BookItem> _similar = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final detailFuture = widget.api.book(widget.bookId);
      final reviewsFuture = _optional(
        () => widget.api.reviews(widget.bookId, limit: 3),
        const <BookReview>[],
      );
      final similarFuture = _optional(
        () => widget.api.similar(widget.bookId, limit: 6),
        const <BookItem>[],
      );
      final detail = await detailFuture;
      final reviews = await reviewsFuture;
      final similar = await similarFuture;
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _reviews = reviews;
        _similar = similar;
        _loading = false;
      });
    } on ApiFailure {
      if (!mounted) return;
      setState(() {
        _error = 'Couldn’t load book details';
        _loading = false;
      });
    }
  }

  Future<T> _optional<T>(Future<T> Function() run, T fallback) async {
    try {
      return await run();
    } on ApiFailure {
      return fallback;
    }
  }

  void _openBook(BookItem book) {
    BookDetailsScreen.open(
      context,
      api: widget.api,
      bookId: book.id,
      initialBook: book,
    );
  }

  void _openSummarySheet(BookDetail detail) {
    showAppSheet<void>(
      context,
      (_) => _AsyncSheet<BookSummary>(
        title: 'Book summary',
        subtitle: detail.item.title,
        loadingLabel: 'Loading summary…',
        load: () => widget.api.summary(detail.item.id),
        builder: (summary) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (summary.summary case final text? when text.isNotEmpty)
              Text(
                text,
                style: const TextStyle(color: ink, fontSize: 16, height: 1.5),
              ),
            if (summary.keyPoints.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text(
                'Key points',
                style: TextStyle(
                  color: ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              for (final point in summary.keyPoints)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    '• $point',
                    style: const TextStyle(
                      color: muted,
                      fontSize: 15,
                      height: 1.45,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  void _openReviewsSheet(BookDetail detail) {
    showAppSheet<void>(
      context,
      (_) => _AsyncSheet<List<BookReview>>(
        title: 'Reader reviews',
        loadingLabel: 'Loading reviews…',
        load: () => widget.api.reviews(detail.item.id),
        builder: (reviews) => reviews.isEmpty
            ? const Text(
                'No reader reviews yet.',
                style: TextStyle(color: muted, fontSize: 15),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final review in reviews) _ReviewCard(review: review),
                ],
              ),
      ),
    );
  }

  void _showPendingAction(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final item = _detail?.item ?? widget.initialBook;
    return Scaffold(
      appBar: AppBar(title: const Text('Book details')),
      bottomNavigationBar: item == null
          ? null
          : Container(
              decoration: BoxDecoration(
                color: surface,
                border: Border(
                  top: BorderSide(color: line.withValues(alpha: 0.7)),
                ),
                boxShadow: [
                  BoxShadow(
                    color: ink.withValues(alpha: 0.06),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  child: Center(
                    heightFactor: 1,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 430),
                      child: Row(
                        children: [
                          Semantics(
                            button: true,
                            label: 'Save to shelf',
                            child: Tooltip(
                              message: 'Save to shelf',
                              child: Material(
                                color: surface,
                                borderRadius: BorderRadius.circular(16),
                                child: InkWell(
                                  onTap: () => _showPendingAction(
                                    'Saving to shelves will be added in the next milestone.',
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  child: Container(
                                    width: 52,
                                    height: 52,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: line),
                                    ),
                                    child: const Icon(
                                      Icons.bookmark_border_rounded,
                                      color: ink,
                                      size: 22,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              onPressed: item.available
                                  ? () => _showPendingAction(
                                      'Borrowing will be added in the next milestone.',
                                    )
                                  : null,
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 52),
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(999),
                                  ),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    item.available
                                        ? 'Borrow book'
                                        : 'Unavailable',
                                  ),
                                  if (item.available) ...[
                                    const SizedBox(width: 8),
                                    const Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 18,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
      body: SafeArea(
        top: false,
        child: PageScrollFrame(onRefresh: _load, child: _buildBody()),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading && _detail == null) {
      return const _DetailsSkeleton();
    }
    if (_error != null && _detail == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RequestError(_error!),
          FilledButton(onPressed: _load, child: const Text('Try again')),
        ],
      );
    }
    final detail = _detail;
    if (detail == null) return const SizedBox.shrink();
    final item = detail.item;
    final available = item.available;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: line.withValues(alpha: 0.7)),
            boxShadow: [
              BoxShadow(
                color: ink.withValues(alpha: 0.05),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: inset,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: BookCover(
                      title: item.title,
                      coverUrl: item.coverUrl,
                      width: 92,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            item.title,
                            style: const TextStyle(
                              color: ink,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.5,
                              height: 1.18,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.author,
                          style: const TextStyle(color: muted, fontSize: 15),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: available ? sage : amberSurface,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            available ? 'Available to borrow' : 'Unavailable',
                            style: TextStyle(
                              color: available ? forest : amber,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (item.ratingCount > 0) ...[
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                color: starGold,
                                size: 17,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  '${item.rating.toStringAsFixed(1)} · ${item.ratingCount} ratings',
                                  style: const TextStyle(
                                    color: muted,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                        if (detail.shelfLocation case final shelf?
                            when shelf.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Shelf $shelf',
                            style: const TextStyle(
                              color: muted,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              if (item.formats.isNotEmpty) ...[
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final format in item.formats)
                      _InfoPill(label: formatLabel(format)),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: line.withValues(alpha: 0.7)),
            boxShadow: [
              BoxShadow(
                color: ink.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'About the book',
                style: TextStyle(
                  color: ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                detail.description?.isNotEmpty == true
                    ? detail.description!
                    : 'No description available.',
                style: const TextStyle(color: muted, fontSize: 15, height: 1.5),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: () => _openSummarySheet(detail),
                  child: const Text('Read summary'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                item.ratingCount > 0
                    ? 'Reader reviews (${item.rating.toStringAsFixed(1)})'
                    : 'Reader reviews',
                style: const TextStyle(
                  color: ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton(
              onPressed: () => _openReviewsSheet(detail),
              child: const Text('View all →'),
            ),
          ],
        ),
        if (_reviews.isEmpty)
          const Text(
            'No reader reviews yet.',
            style: TextStyle(color: muted, fontSize: 14),
          )
        else
          _ReviewCard(review: _reviews.first),
        if (_similar.isNotEmpty) ...[
          const SizedBox(height: 24),
          const Text(
            'Similar books',
            style: TextStyle(
              color: ink,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          BookGrid(books: _similar, onTap: _openBook),
        ],
      ],
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: surface,
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: line),
    ),
    child: Text(
      label,
      style: const TextStyle(
        color: ink,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final BookReview review;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${review.rating} / 5 · ${review.userName}',
            style: const TextStyle(
              color: ink,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (review.content case final content? when content.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              content,
              style: const TextStyle(color: muted, fontSize: 14, height: 1.45),
            ),
          ],
        ],
      ),
    ),
  );
}

class _AsyncSheet<T> extends StatefulWidget {
  const _AsyncSheet({
    required this.title,
    this.subtitle,
    required this.loadingLabel,
    required this.load,
    required this.builder,
  });

  final String title;
  final String? subtitle;
  final String loadingLabel;
  final Future<T> Function() load;
  final Widget Function(T data) builder;

  @override
  State<_AsyncSheet<T>> createState() => _AsyncSheetState<T>();
}

class _AsyncSheetState<T> extends State<_AsyncSheet<T>> {
  T? _data;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await widget.load();
      if (!mounted) return;
      setState(() {
        _data = result;
        _loading = false;
      });
    } on ApiFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _error = failure.message;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        widget.title,
        style: const TextStyle(
          color: ink,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      if (widget.subtitle case final subtitle?) ...[
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: const TextStyle(
            color: muted,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
      const SizedBox(height: 16),
      if (_loading)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Center(child: Text(widget.loadingLabel)),
        )
      else if (_error case final error?) ...[
        RequestError(error),
        FilledButton(onPressed: _load, child: const Text('Try again')),
      ] else if (_data case final data?)
        widget.builder(data),
    ],
  );
}

class _DetailsSkeleton extends StatelessWidget {
  const _DetailsSkeleton();

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Loading book details',
    excludeSemantics: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 104,
              height: 156,
              decoration: BoxDecoration(
                color: inset,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 28,
                    decoration: BoxDecoration(
                      color: inset,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(height: 10),
                  FractionallySizedBox(
                    widthFactor: 0.65,
                    child: Container(
                      height: 16,
                      decoration: BoxDecoration(
                        color: inset,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Container(
          height: 80,
          decoration: BoxDecoration(
            color: inset,
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ],
    ),
  );
}
