import 'dart:async';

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

enum _SortOption {
  titleAsc('Title, A to Z', 'title', 'asc'),
  titleDesc('Title, Z to A', 'title', 'desc'),
  ratingDesc('Highest rated', 'rating', 'desc'),
  newest('Newest', 'created_at', 'desc');

  const _SortOption(this.label, this.sort, this.order);

  final String label;
  final String sort;
  final String order;
}

class BrowseController extends ChangeNotifier {
  bool _pendingFocus = false;
  bool _pendingFilters = false;
  bool _hasPendingCategory = false;
  String? _pendingCategory;
  Future<void> Function()? _onRefresh;

  void focusSearch() {
    _pendingFocus = true;
    notifyListeners();
  }

  void openFilters() {
    _pendingFilters = true;
    notifyListeners();
  }

  void selectCategory(String? category) {
    _hasPendingCategory = true;
    _pendingCategory = category;
    notifyListeners();
  }

  Future<void> refresh() => _onRefresh?.call() ?? Future.value();
}

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({
    super.key,
    required this.client,
    this.signedIn = true,
    this.onExit,
    this.controller,
    this.onOpenBook,
  });

  final ApiClient client;
  final bool signedIn;
  final VoidCallback? onExit;
  final BrowseController? controller;
  final ValueChanged<BookItem>? onOpenBook;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  static const _pageSize = 20;

  late final CatalogApi _api = CatalogApi(widget.client);
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();

  Timer? _debounce;
  List<BookItem> _books = const [];
  List<BookItem> _suggestions = const [];
  List<CategoryItem> _categories = const [];
  String _submittedQuery = '';
  String? _category;
  BookFormat? _format;
  bool _onlyAvailable = false;
  _SortOption? _sort;
  bool _loading = false;
  bool _loadingMore = false;
  bool _hasMore = false;
  String? _error;
  String? _loadMoreError;

  bool get _hasActiveFilters =>
      _submittedQuery.isNotEmpty ||
      _category != null ||
      _format != null ||
      _onlyAvailable ||
      _sort != null;

  @override
  void initState() {
    super.initState();
    _attachController(widget.controller);
    _applyPendingControllerActions(initial: true);
    _load(reset: true);
  }

  @override
  void didUpdateWidget(covariant CatalogScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._onRefresh = null;
      oldWidget.controller?.removeListener(_onControllerChanged);
      _attachController(widget.controller);
    }
  }

  void _attachController(BrowseController? controller) {
    if (controller == null) return;
    controller._onRefresh = () => _load(reset: true);
    controller.addListener(_onControllerChanged);
  }

  void _onControllerChanged() {
    if (!mounted) return;
    _applyPendingControllerActions(initial: false);
  }

  void _applyPendingControllerActions({required bool initial}) {
    final controller = widget.controller;
    if (controller == null) return;
    if (controller._hasPendingCategory) {
      controller._hasPendingCategory = false;
      _category = controller._pendingCategory;
      if (!initial) _load(reset: true);
    }
    if (controller._pendingFocus) {
      controller._pendingFocus = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _searchFocus.requestFocus();
      });
    }
    if (controller._pendingFilters) {
      controller._pendingFilters = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openFormatSheet();
      });
    }
  }

  @override
  void dispose() {
    widget.controller?._onRefresh = null;
    widget.controller?.removeListener(_onControllerChanged);
    _debounce?.cancel();
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  Future<void> _load({required bool reset}) async {
    if (reset ? _loading : (_loading || _loadingMore)) return;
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
      final page = _submittedQuery.isNotEmpty
          ? await _api.search(
              _submittedQuery,
              offset: offset,
              limit: _pageSize,
              category: _category,
              format: _format,
            )
          : await _api.books(
              offset: offset,
              limit: _pageSize,
              category: _category,
              format: _format,
              status: _onlyAvailable ? 'available' : null,
              sort: _sort?.sort,
              order: _sort?.order,
            );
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

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    setState(() {});
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      setState(() => _suggestions = const []);
      if (_submittedQuery.isNotEmpty) {
        _submittedQuery = '';
        _load(reset: true);
      }
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 250), () async {
      try {
        final items = await _api.suggestions(trimmed);
        if (!mounted || _searchController.text.trim() != trimmed) return;
        setState(() => _suggestions = items);
      } on ApiFailure {
        if (mounted) setState(() => _suggestions = const []);
      }
    });
  }

  void _submitSearch([String? raw]) {
    _debounce?.cancel();
    final query = (raw ?? _searchController.text).trim();
    _searchFocus.unfocus();
    setState(() {
      _submittedQuery = query;
      _suggestions = const [];
    });
    _load(reset: true);
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() {
      _suggestions = const [];
      _submittedQuery = '';
    });
    _load(reset: true);
  }

  void _clearFilters() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() {
      _submittedQuery = '';
      _suggestions = const [];
      _category = null;
      _format = null;
      _onlyAvailable = false;
      _sort = null;
    });
    _load(reset: true);
  }

  void _openBook(BookItem book) {
    if (widget.onOpenBook case final callback?) {
      callback(book);
      return;
    }
    BookDetailsScreen.open(
      context,
      api: _api,
      bookId: book.id,
      initialBook: book,
    );
  }

  Future<void> _openCategorySheet() async {
    if (_categories.isEmpty) {
      try {
        final list = await _api.categories();
        if (mounted) _categories = list;
      } on ApiFailure {
        // Keep the sheet usable with "All categories" even if loading fails.
      }
    }
    if (!mounted) return;
    final selected = await showAppSheet<String?>(
      context,
      (context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Categories',
            style: TextStyle(
              color: ink,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          _SheetChoice(
            label: 'All categories',
            selected: _category == null,
            onTap: () => Navigator.pop(context, ''),
          ),
          for (final cat in _categories)
            _SheetChoice(
              label: cat.bookCount > 0
                  ? '${cat.name} (${cat.bookCount})'
                  : cat.name,
              selected: _category == cat.name,
              onTap: () => Navigator.pop(context, cat.name),
            ),
        ],
      ),
    );
    if (selected == null || !mounted) return;
    setState(() => _category = selected.isEmpty ? null : selected);
    _load(reset: true);
  }

  Future<void> _openFormatSheet() async {
    var draftFormat = _format;
    var draftAvailable = _onlyAvailable;
    final applied = await showAppSheet<bool>(
      context,
      (context) => StatefulBuilder(
        builder: (context, setSheetState) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Filter books',
              style: TextStyle(
                color: ink,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Format',
              style: TextStyle(
                color: ink,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                PillChip(
                  label: 'Any format',
                  selected: draftFormat == null,
                  onTap: () => setSheetState(() => draftFormat = null),
                ),
                for (final format in BookFormat.values)
                  PillChip(
                    label: format.label,
                    selected: draftFormat == format,
                    onTap: () => setSheetState(() => draftFormat = format),
                  ),
              ],
            ),
            if (_submittedQuery.isEmpty) ...[
              const SizedBox(height: 16),
              const Text(
                'Availability',
                style: TextStyle(
                  color: ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  PillChip(
                    label: 'Any status',
                    selected: !draftAvailable,
                    onTap: () => setSheetState(() => draftAvailable = false),
                  ),
                  PillChip(
                    label: 'Available',
                    selected: draftAvailable,
                    onTap: () => setSheetState(() => draftAvailable = true),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      draftFormat = null;
                      draftAvailable = false;
                      Navigator.pop(context, true);
                    },
                    child: const Text('Clear all'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Apply filters'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (applied != true || !mounted) return;
    setState(() {
      _format = draftFormat;
      _onlyAvailable = draftAvailable;
    });
    _load(reset: true);
  }

  Future<void> _openSortSheet() async {
    var draftSort = _sort ?? _SortOption.titleAsc;
    final applied = await showAppSheet<bool>(
      context,
      (context) => StatefulBuilder(
        builder: (context, setSheetState) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Sort books',
              style: TextStyle(
                color: ink,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            for (final option in _SortOption.values)
              _SheetChoice(
                label: option.label,
                selected: draftSort == option,
                onTap: () => setSheetState(() => draftSort = option),
              ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Apply sort'),
            ),
          ],
        ),
      ),
    );
    if (applied != true || !mounted) return;
    setState(() => _sort = draftSort);
    _load(reset: true);
  }

  String _countLabel() {
    final count = _books.length;
    if (_submittedQuery.isNotEmpty) {
      return count == 1
          ? '1 result for “$_submittedQuery”'
          : '$count results for “$_submittedQuery”';
    }
    if (_category case final category?) {
      return count == 1 ? '1 book in $category' : '$count books in $category';
    }
    return count == 1 ? '1 book' : '$count books';
  }

  @override
  Widget build(BuildContext context) {
    final queryText = _searchController.text.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeading('Browse books'),
        const SizedBox(height: 4),
        const Text(
          'Discover ebooks, audiobooks, and library picks.',
          style: TextStyle(color: muted, fontSize: 14, height: 1.4),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _searchController,
          focusNode: _searchFocus,
          textInputAction: TextInputAction.search,
          onChanged: _onQueryChanged,
          onSubmitted: _submitSearch,
          decoration: InputDecoration(
            hintText: 'Search books, authors, or ISBN',
            fillColor: surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(999),
              borderSide: const BorderSide(color: line),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(999),
              borderSide: const BorderSide(color: line),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(999),
              borderSide: const BorderSide(color: forest, width: 2),
            ),
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    tooltip: 'Clear query',
                    onPressed: _clearSearch,
                    icon: const Icon(Icons.close),
                  )
                : null,
          ),
        ),
        if (_suggestions.isNotEmpty ||
            (queryText.isNotEmpty && queryText != _submittedQuery)) ...[
          const SizedBox(height: 8),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final item in _suggestions.take(5))
                  ListTile(
                    title: Text(item.title),
                    subtitle: Text(item.author),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _openBook(item),
                  ),
                if (queryText.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: FilledButton(
                      onPressed: _submitSearch,
                      child: Text('Search for “$queryText”'),
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              PillChip(
                label:
                    _format?.label ?? (_onlyAvailable ? 'Available' : 'Filter'),
                leadingIcon: Icons.tune_rounded,
                selected: _format != null || _onlyAvailable,
                onTap: _openFormatSheet,
              ),
              if (_submittedQuery.isEmpty) ...[
                const SizedBox(width: 8),
                PillChip(
                  label: _sort?.label ?? 'Sort',
                  showChevron: true,
                  selected: _sort != null,
                  onTap: _openSortSheet,
                ),
              ],
              const SizedBox(width: 8),
              PillChip(
                label: _category ?? 'Category',
                showChevron: true,
                selected: _category != null,
                onTap: _openCategorySheet,
              ),
            ],
          ),
        ),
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
              children: [for (var i = 0; i < 3; i++) _skeletonCard()],
            ),
          )
        else if (_books.isEmpty) ...[
          Text(
            _hasActiveFilters
                ? 'No books match these filters'
                : 'No books available.',
            style: const TextStyle(color: muted, fontSize: 16),
          ),
          if (_hasActiveFilters) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _clearFilters,
              child: const Text('Clear filters'),
            ),
          ],
        ] else ...[
          Text(
            _countLabel(),
            style: const TextStyle(
              color: muted,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          BookGrid(books: _books, onTap: _openBook),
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
        if (widget.onExit case final onExit?) ...[
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: _loading ? null : onExit,
            child: Text(widget.signedIn ? 'Back to profile' : 'Sign in'),
          ),
        ],
      ],
    );
  }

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

class _SheetChoice extends StatelessWidget {
  const _SheetChoice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    selected: selected,
    selectedTileColor: sage,
    selectedColor: forest,
    leading: Icon(
      selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
      color: selected ? forest : muted,
    ),
    title: Text(
      label,
      style: TextStyle(
        color: selected ? forest : ink,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
    ),
    onTap: onTap,
  );
}
