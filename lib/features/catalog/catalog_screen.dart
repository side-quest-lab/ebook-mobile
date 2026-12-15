import 'package:material_ui/material_ui.dart';

import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/page_heading.dart';
import '../../core/widgets/request_error.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({
    super.key,
    required this.client,
    required this.signedIn,
    required this.onExit,
  });

  final ApiClient client;
  final bool signedIn;
  final VoidCallback onExit;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  List<({String title, String author})> _books = const [];
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await widget.client.request('/api/books?limit=20');
      if (list is! List<Object?>) {
        throw const ApiFailure(
          'RESPONSE_ERROR',
          'Couldn’t read the catalog. Try again.',
        );
      }
      if (!mounted) return;
      _books = [
        for (final book in list)
          if (book case {
            'title': final String title,
            'author': final String author,
          })
            (title: title, author: author),
      ];
    } on ApiFailure {
      _error = 'Couldn’t load books';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const PageHeading('Browse books'),
      const SizedBox(height: 16),
      if (_error case final error?) ...[
        RequestError(error),
        FilledButton(onPressed: _load, child: const Text('Try again')),
      ] else if (!_loading && _books.isEmpty)
        const Text('No books available.')
      else
        for (final book in _books)
          Card(
            child: ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: Text(book.title),
              subtitle: Text(book.author),
            ),
          ),
      if (_loading && _books.isEmpty)
        Semantics(
          label: 'Loading books',
          excludeSemantics: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [for (var i = 0; i < 3; i++) _skeletonCard()],
          ),
        ),
      const SizedBox(height: 16),
      OutlinedButton(
        onPressed: _loading ? null : widget.onExit,
        child: Text(widget.signedIn ? 'Back to profile' : 'Sign in'),
      ),
    ],
  );

  Widget _skeletonCard() => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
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
                FractionallySizedBox(
                  widthFactor: 0.7,
                  child: Container(
                    height: 14,
                    decoration: BoxDecoration(
                      color: inset,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                FractionallySizedBox(
                  widthFactor: 0.45,
                  child: Container(
                    height: 12,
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
    ),
  );
}
