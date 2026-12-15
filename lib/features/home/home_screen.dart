import 'package:material_ui/material_ui.dart';

import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/request_error.dart';
import '../auth/auth_controller.dart';
import '../catalog/book_cover.dart';
import '../catalog/book_list_screen.dart';
import '../catalog/catalog_api.dart';
import '../catalog/catalog_models.dart';

class HomeController {
  Future<void> Function()? _onRefresh;

  Future<void> refresh() => _onRefresh?.call() ?? Future.value();
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.api,
    required this.auth,
    required this.onOpenSearch,
    required this.onOpenFilters,
    required this.onSelectCategory,
    required this.onOpenBook,
    this.controller,
  });

  final CatalogApi api;
  final AuthController auth;
  final VoidCallback onOpenSearch;
  final VoidCallback onOpenFilters;
  final ValueChanged<String?> onSelectCategory;
  final void Function(String bookId, {BookItem? initial}) onOpenBook;
  final HomeController? controller;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _bannerController = PageController();

  List<CategoryItem> _categories = const [];
  List<BannerItem> _banners = const [];
  List<BookItem> _featured = const [];
  List<BookItem> _trending = const [];
  List<ReadingProgressItem> _continueReading = const [];
  int _bannerPage = 0;
  bool _loading = true;
  bool _loadedOnce = false;
  bool _wasSignedIn = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _wasSignedIn = widget.auth.account != null;
    widget.auth.addListener(_onAuthChanged);
    widget.controller?._onRefresh = _load;
    _load();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._onRefresh = null;
      widget.controller?._onRefresh = _load;
    }
    if (oldWidget.auth != widget.auth) {
      oldWidget.auth.removeListener(_onAuthChanged);
      _wasSignedIn = widget.auth.account != null;
      widget.auth.addListener(_onAuthChanged);
    }
  }

  @override
  void dispose() {
    widget.controller?._onRefresh = null;
    widget.auth.removeListener(_onAuthChanged);
    _bannerController.dispose();
    super.dispose();
  }

  void _onAuthChanged() {
    final signedIn = widget.auth.account != null;
    if (signedIn == _wasSignedIn) return;
    _wasSignedIn = signedIn;
    if (signedIn) {
      _load();
    } else {
      setState(() => _continueReading = const []);
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    var failures = 0;
    Future<T> fetch<T>(Future<T> Function() run, T fallback) async {
      try {
        return await run();
      } on ApiFailure {
        failures++;
        return fallback;
      }
    }

    Future<List<ReadingProgressItem>> fetchContinue() async {
      if (widget.auth.account == null) return const [];
      try {
        return await widget.auth.authorized(widget.api.continueReading);
      } on Object catch (error) {
        if (error is SessionExpired || error is ApiFailure) return const [];
        rethrow;
      }
    }

    final results = await Future.wait([
      fetch(widget.api.categories, const <CategoryItem>[]),
      fetch(widget.api.banners, const <BannerItem>[]),
      fetch(widget.api.featured, const <BookItem>[]),
      fetch(widget.api.trending, const <BookItem>[]),
      fetchContinue(),
    ]);

    if (!mounted) return;
    final actionableBanners = (results[1] as List<BannerItem>)
        .where((b) => b.isActionable)
        .toList();
    setState(() {
      _categories = results[0] as List<CategoryItem>;
      _banners = actionableBanners;
      if (_bannerPage >= actionableBanners.length) _bannerPage = 0;
      _featured = results[2] as List<BookItem>;
      _trending = results[3] as List<BookItem>;
      _continueReading = results[4] as List<ReadingProgressItem>;
      _loading = false;
      _loadedOnce = true;
      _error = failures == 4 ? 'Couldn’t load books' : null;
    });
  }

  void _goToBanner(int index) {
    if (index < 0 || index >= _banners.length) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _bannerController.jumpToPage(index);
    } else {
      _bannerController.animateToPage(
        index,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _openFeaturedList() {
    BookListScreen.open(
      context,
      title: 'Featured books',
      api: widget.api,
      loadPage: (offset, limit) =>
          widget.api.featured(offset: offset, limit: limit),
    );
  }

  void _openTrendingList() {
    BookListScreen.open(
      context,
      title: 'Trending books',
      api: widget.api,
      loadPage: (offset, limit) =>
          widget.api.trending(offset: offset, limit: limit),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading && !_loadedOnce) {
      return const _HomeSkeleton();
    }
    if (_error != null &&
        _categories.isEmpty &&
        _banners.isEmpty &&
        _featured.isEmpty &&
        _trending.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RequestError(_error!),
          FilledButton(onPressed: _load, child: const Text('Try again')),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SearchRow(
          onOpenSearch: widget.onOpenSearch,
          onOpenFilters: widget.onOpenFilters,
        ),
        if (_categories.isNotEmpty) ...[
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                PillChip(
                  label: 'All',
                  selected: true,
                  filledSelected: true,
                  onTap: () => widget.onSelectCategory(null),
                ),
                for (final category in _categories) ...[
                  const SizedBox(width: 8),
                  PillChip(
                    label: category.name,
                    selected: false,
                    onTap: () => widget.onSelectCategory(category.name),
                  ),
                ],
              ],
            ),
          ),
        ],
        if (_banners.length == 1) ...[
          const SizedBox(height: 14),
          _FeatureBanner(banner: _banners.first, onOpenBook: widget.onOpenBook),
        ] else if (_banners.length > 1) ...[
          const SizedBox(height: 14),
          SizedBox(
            height: 176,
            child: PageView.builder(
              controller: _bannerController,
              itemCount: _banners.length,
              onPageChanged: (index) => setState(() => _bannerPage = index),
              itemBuilder: (context, index) => _FeatureBanner(
                banner: _banners[index],
                onOpenBook: widget.onOpenBook,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < _banners.length; i++)
                Semantics(
                  button: true,
                  selected: i == _bannerPage,
                  label: 'Banner ${i + 1} of ${_banners.length}',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _goToBanner(i),
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: Center(
                        child: Container(
                          width: i == _bannerPage ? 20 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i == _bannerPage
                                ? forest
                                : controlLine.withValues(alpha: 0.32),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
        if (_continueReading.isNotEmpty) ...[
          const SizedBox(height: 22),
          const _SectionTitle('Continue reading'),
          const SizedBox(height: 10),
          for (final progress in _continueReading) ...[
            _ContinueCard(
              item: progress,
              onTap: () => widget.onOpenBook(progress.bookId),
            ),
            const SizedBox(height: 10),
          ],
        ],
        if (_featured.isNotEmpty) ...[
          const SizedBox(height: 22),
          _SectionHeader('Featured', onViewAll: _openFeaturedList),
          const SizedBox(height: 10),
          BookGrid(
            books: _featured,
            onTap: (book) => widget.onOpenBook(book.id, initial: book),
          ),
        ],
        if (_trending.isNotEmpty) ...[
          const SizedBox(height: 24),
          _SectionHeader('Trending', onViewAll: _openTrendingList),
          const SizedBox(height: 10),
          BookGrid(
            books: _trending,
            onTap: (book) => widget.onOpenBook(book.id, initial: book),
          ),
        ],
        if (_categories.isEmpty &&
            _banners.isEmpty &&
            _continueReading.isEmpty &&
            _featured.isEmpty &&
            _trending.isEmpty) ...[
          const SizedBox(height: 24),
          const Text(
            'No books available.',
            style: TextStyle(color: muted, fontSize: 16),
          ),
        ],
      ],
    );
  }
}

class _SearchRow extends StatelessWidget {
  const _SearchRow({required this.onOpenSearch, required this.onOpenFilters});

  final VoidCallback onOpenSearch;
  final VoidCallback onOpenFilters;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Semantics(
          button: true,
          label: 'Search books, authors, or ISBN',
          child: Container(
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: line),
              boxShadow: [
                BoxShadow(
                  color: ink.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onOpenSearch,
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.search_rounded, color: muted, size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Search books, authors, or ISBN',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: muted, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(width: 10),
      Semantics(
        button: true,
        label: 'Filter books',
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: surface,
            shape: BoxShape.circle,
            border: Border.all(color: line),
            boxShadow: [
              BoxShadow(
                color: ink.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onOpenFilters,
              customBorder: const CircleBorder(),
              child: const Icon(Icons.tune_rounded, color: ink, size: 20),
            ),
          ),
        ),
      ),
    ],
  );
}

class _FeatureBanner extends StatelessWidget {
  const _FeatureBanner({required this.banner, required this.onOpenBook});

  final BannerItem banner;
  final void Function(String bookId, {BookItem? initial}) onOpenBook;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [forest, forestDeep],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(24),
      boxShadow: [
        BoxShadow(
          color: forestDeep.withValues(alpha: 0.22),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    clipBehavior: Clip.antiAlias,
    child: Stack(
      children: [
        Positioned(
          right: -28,
          top: -28,
          child: Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.08),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      banner.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        height: 1.18,
                        letterSpacing: -0.4,
                      ),
                    ),
                    if (banner.subtitle case final subtitle?
                        when subtitle.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.84),
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ],
                    if (banner.bookId case final bookId?
                        when bookId.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () => onOpenBook(bookId),
                        style: FilledButton.styleFrom(
                          backgroundColor: surface,
                          foregroundColor: forest,
                          minimumSize: const Size(0, 48),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.all(
                              Radius.circular(999),
                            ),
                          ),
                        ),
                        child: const Text('View featured book →'),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 14),
              BookCover(
                title: banner.title,
                coverUrl: banner.imageUrl,
                width: 86,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.item, required this.onTap});

  final ReadingProgressItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final progress = (item.progressPercent / 100).clamp(0.0, 1.0);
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
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                BookCover(
                  title: item.title,
                  coverUrl: item.coverUrl,
                  width: 52,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: ink,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.progressLabel,
                        style: const TextStyle(
                          color: muted,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(999),
                        backgroundColor: sage,
                        color: forest,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: forest,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: const TextStyle(
      color: ink,
      fontSize: 20,
      fontWeight: FontWeight.w700,
      height: 1.25,
      letterSpacing: -0.3,
    ),
  );
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title, {required this.onViewAll});

  final String title;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: ink,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            height: 1.25,
            letterSpacing: -0.3,
          ),
        ),
      ),
      const SizedBox(width: 8),
      TextButton(
        onPressed: onViewAll,
        style: TextButton.styleFrom(
          foregroundColor: forest,
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          padding: const EdgeInsets.symmetric(horizontal: 8),
        ),
        child: const Text('View all →'),
      ),
    ],
  );
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Loading books',
    excludeSemantics: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 48,
          decoration: BoxDecoration(
            color: inset,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          height: 152,
          decoration: BoxDecoration(
            color: inset,
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: Container(
                height: 210,
                decoration: BoxDecoration(
                  color: inset,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                height: 210,
                decoration: BoxDecoration(
                  color: inset,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
