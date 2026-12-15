import 'package:material_ui/material_ui.dart';

import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/page_heading.dart';
import '../../core/widgets/request_error.dart';
import 'book_cover.dart';
import 'book_details_screen.dart';
import 'catalog_api.dart';
import 'catalog_models.dart';

class BookListScreen extends StatefulWidget {
  const BookListScreen({
    super.key,
    required this.title,
    required this.api,
    required this.loadPage,
  });

  final String title;
  final CatalogApi api;
  final Future<List<BookItem>> Function(int offset, int limit) loadPage;

  static void open(
    BuildContext context, {
    required String title,
    required CatalogApi api,
    required Future<List<BookItem>> Function(int offset, int limit) loadPage,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            BookListScreen(title: title, api: api, loadPage: loadPage),
      ),
    );
  }

  @override
  State<BookListScreen> createState() => _BookListScreenState();
}

class _BookListScreenState extends State<BookListScreen> {
  static const _pageSize = 20;

  List<BookItem> _books = const [];
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = false;
  String? _error;
  String? _loadMoreError;

  @override
  void initState() {
    super.initState();
    _load(reset: true);
  }

  Future<void> _load({required bool reset}) async {
    if (!reset && (_loading || _loadingMore)) return;
    final offset = reset ? 0 : _books.length;
    setState(() {
      if (reset) {
        _loading = true;
        _error = null;
        _loadMoreError = null;
      } else {
        _loadingMore = true;
        _loadMoreError = null;
      }
    });
    try {
      final page = await widget.loadPage(offset, _pageSize);
      if (!mounted) return;
      setState(() {
        _books = reset ? page : [..._books, ...page];
        _hasMore = page.length == _pageSize;
      });
    } on ApiFailure {
      if (!mounted) return;
      setState(() {
        if (reset) {
          _error = 'Couldn’t load books';
        } else {
          _loadMoreError = 'Couldn’t load more books';
        }
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadingMore = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.title)),
    body: SafeArea(
      top: false,
      child: PageScrollFrame(
        onRefresh: () => _load(reset: true),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PageHeading(widget.title),
            const SizedBox(height: 16),
            if (_error case final error? when _books.isEmpty) ...[
              RequestError(error),
              FilledButton(
                onPressed: () => _load(reset: true),
                child: const Text('Try again'),
              ),
            ] else if (_loading && _books.isEmpty)
              Semantics(
                label: 'Loading books',
                excludeSemantics: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < 3; i++)
                      Container(
                        height: 96,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: inset,
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                  ],
                ),
              )
            else if (_books.isEmpty)
              const Text(
                'No books available.',
                style: TextStyle(color: muted, fontSize: 16),
              )
            else ...[
              BookGrid(
                books: _books,
                onTap: (book) => BookDetailsScreen.open(
                  context,
                  api: widget.api,
                  bookId: book.id,
                  initialBook: book,
                ),
              ),
              if (_loadMoreError case final err?) ...[
                const SizedBox(height: 16),
                RequestError(err),
                OutlinedButton(
                  onPressed: () => _load(reset: false),
                  child: const Text('Try again'),
                ),
              ] else if (_hasMore) ...[
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: _loadingMore ? null : () => _load(reset: false),
                  child: Text(_loadingMore ? 'Loading…' : 'Load more'),
                ),
              ],
            ],
          ],
        ),
      ),
    ),
  );
}
