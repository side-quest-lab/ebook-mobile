// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'books_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(booksApiService)
final booksApiServiceProvider = BooksApiServiceProvider._();

final class BooksApiServiceProvider
    extends
        $FunctionalProvider<BooksApiService, BooksApiService, BooksApiService>
    with $Provider<BooksApiService> {
  BooksApiServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'booksApiServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$booksApiServiceHash();

  @$internal
  @override
  $ProviderElement<BooksApiService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BooksApiService create(Ref ref) {
    return booksApiService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BooksApiService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BooksApiService>(value),
    );
  }
}

String _$booksApiServiceHash() => r'548eba899e1745d78c28eca78c7ca58c5b083356';

@ProviderFor(booksRepository)
final booksRepositoryProvider = BooksRepositoryProvider._();

final class BooksRepositoryProvider
    extends
        $FunctionalProvider<BooksRepository, BooksRepository, BooksRepository>
    with $Provider<BooksRepository> {
  BooksRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'booksRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$booksRepositoryHash();

  @$internal
  @override
  $ProviderElement<BooksRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BooksRepository create(Ref ref) {
    return booksRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BooksRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BooksRepository>(value),
    );
  }
}

String _$booksRepositoryHash() => r'b3df668b70943e4ec5f523c04fca72f749f15afc';

@ProviderFor(featuredBooks)
final featuredBooksProvider = FeaturedBooksProvider._();

final class FeaturedBooksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Book>>,
          List<Book>,
          FutureOr<List<Book>>
        >
    with $FutureModifier<List<Book>>, $FutureProvider<List<Book>> {
  FeaturedBooksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'featuredBooksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$featuredBooksHash();

  @$internal
  @override
  $FutureProviderElement<List<Book>> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<Book>> create(Ref ref) {
    return featuredBooks(ref);
  }
}

String _$featuredBooksHash() => r'de70f69b3a4034cfcaac414e353eda754622c69c';

@ProviderFor(trendingBooks)
final trendingBooksProvider = TrendingBooksProvider._();

final class TrendingBooksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Book>>,
          List<Book>,
          FutureOr<List<Book>>
        >
    with $FutureModifier<List<Book>>, $FutureProvider<List<Book>> {
  TrendingBooksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'trendingBooksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$trendingBooksHash();

  @$internal
  @override
  $FutureProviderElement<List<Book>> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<Book>> create(Ref ref) {
    return trendingBooks(ref);
  }
}

String _$trendingBooksHash() => r'd3cff4ee6fb7fb4c348e806ebd6f18220e83ea21';

@ProviderFor(categories)
final categoriesProvider = CategoriesProvider._();

final class CategoriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Category>>,
          List<Category>,
          FutureOr<List<Category>>
        >
    with $FutureModifier<List<Category>>, $FutureProvider<List<Category>> {
  CategoriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'categoriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$categoriesHash();

  @$internal
  @override
  $FutureProviderElement<List<Category>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Category>> create(Ref ref) {
    return categories(ref);
  }
}

String _$categoriesHash() => r'2c0f9c6ddfa4357bb211267a1aa09fecec1ea65f';

@ProviderFor(banners)
final bannersProvider = BannersProvider._();

final class BannersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<BannerItem>>,
          List<BannerItem>,
          FutureOr<List<BannerItem>>
        >
    with $FutureModifier<List<BannerItem>>, $FutureProvider<List<BannerItem>> {
  BannersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'bannersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bannersHash();

  @$internal
  @override
  $FutureProviderElement<List<BannerItem>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<BannerItem>> create(Ref ref) {
    return banners(ref);
  }
}

String _$bannersHash() => r'cbb4f0844de24ab89998ae9406895c79fab223aa';

@ProviderFor(bookDetail)
final bookDetailProvider = BookDetailFamily._();

final class BookDetailProvider
    extends $FunctionalProvider<AsyncValue<Book>, Book, FutureOr<Book>>
    with $FutureModifier<Book>, $FutureProvider<Book> {
  BookDetailProvider._({
    required BookDetailFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'bookDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$bookDetailHash();

  @override
  String toString() {
    return r'bookDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Book> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Book> create(Ref ref) {
    final argument = this.argument as String;
    return bookDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is BookDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$bookDetailHash() => r'4b61ecfd1a437ebe90d6c2d8b4bc6b4a77711939';

final class BookDetailFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Book>, String> {
  BookDetailFamily._()
    : super(
        retry: null,
        name: r'bookDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  BookDetailProvider call(String bookId) =>
      BookDetailProvider._(argument: bookId, from: this);

  @override
  String toString() => r'bookDetailProvider';
}

@ProviderFor(similarBooks)
final similarBooksProvider = SimilarBooksFamily._();

final class SimilarBooksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Book>>,
          List<Book>,
          FutureOr<List<Book>>
        >
    with $FutureModifier<List<Book>>, $FutureProvider<List<Book>> {
  SimilarBooksProvider._({
    required SimilarBooksFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'similarBooksProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$similarBooksHash();

  @override
  String toString() {
    return r'similarBooksProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<Book>> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<Book>> create(Ref ref) {
    final argument = this.argument as String;
    return similarBooks(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SimilarBooksProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$similarBooksHash() => r'1532002f4bd1548753f40c75eda62ed98fbd1c66';

final class SimilarBooksFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<Book>>, String> {
  SimilarBooksFamily._()
    : super(
        retry: null,
        name: r'similarBooksProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SimilarBooksProvider call(String bookId) =>
      SimilarBooksProvider._(argument: bookId, from: this);

  @override
  String toString() => r'similarBooksProvider';
}

@ProviderFor(bookReviews)
final bookReviewsProvider = BookReviewsFamily._();

final class BookReviewsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Review>>,
          List<Review>,
          FutureOr<List<Review>>
        >
    with $FutureModifier<List<Review>>, $FutureProvider<List<Review>> {
  BookReviewsProvider._({
    required BookReviewsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'bookReviewsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$bookReviewsHash();

  @override
  String toString() {
    return r'bookReviewsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<Review>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Review>> create(Ref ref) {
    final argument = this.argument as String;
    return bookReviews(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is BookReviewsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$bookReviewsHash() => r'1ebda5667d9cee5c03cfa4744286ee724a622390';

final class BookReviewsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<Review>>, String> {
  BookReviewsFamily._()
    : super(
        retry: null,
        name: r'bookReviewsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  BookReviewsProvider call(String bookId) =>
      BookReviewsProvider._(argument: bookId, from: this);

  @override
  String toString() => r'bookReviewsProvider';
}

@ProviderFor(SearchBooks)
final searchBooksProvider = SearchBooksFamily._();

final class SearchBooksProvider
    extends $AsyncNotifierProvider<SearchBooks, List<Book>> {
  SearchBooksProvider._({
    required SearchBooksFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'searchBooksProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$searchBooksHash();

  @override
  String toString() {
    return r'searchBooksProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  SearchBooks create() => SearchBooks();

  @override
  bool operator ==(Object other) {
    return other is SearchBooksProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$searchBooksHash() => r'0acfeb3bf7f6bd1d717c08d39aeb0cd69350652c';

final class SearchBooksFamily extends $Family
    with
        $ClassFamilyOverride<
          SearchBooks,
          AsyncValue<List<Book>>,
          List<Book>,
          FutureOr<List<Book>>,
          String
        > {
  SearchBooksFamily._()
    : super(
        retry: null,
        name: r'searchBooksProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SearchBooksProvider call(String query) =>
      SearchBooksProvider._(argument: query, from: this);

  @override
  String toString() => r'searchBooksProvider';
}

abstract class _$SearchBooks extends $AsyncNotifier<List<Book>> {
  late final _$args = ref.$arg as String;
  String get query => _$args;

  FutureOr<List<Book>> build(String query);
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<Book>>, List<Book>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Book>>, List<Book>>,
              AsyncValue<List<Book>>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, () => build(_$args));
  }
}

@ProviderFor(BooksList)
final booksListProvider = BooksListFamily._();

final class BooksListProvider
    extends $AsyncNotifierProvider<BooksList, List<Book>> {
  BooksListProvider._({
    required BooksListFamily super.from,
    required ({String? category, String? format, String? sort}) super.argument,
  }) : super(
         retry: null,
         name: r'booksListProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$booksListHash();

  @override
  String toString() {
    return r'booksListProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  BooksList create() => BooksList();

  @override
  bool operator ==(Object other) {
    return other is BooksListProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$booksListHash() => r'd1a61e46aee336aeafb594a4c42e97f7d89c5a51';

final class BooksListFamily extends $Family
    with
        $ClassFamilyOverride<
          BooksList,
          AsyncValue<List<Book>>,
          List<Book>,
          FutureOr<List<Book>>,
          ({String? category, String? format, String? sort})
        > {
  BooksListFamily._()
    : super(
        retry: null,
        name: r'booksListProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  BooksListProvider call({String? category, String? format, String? sort}) =>
      BooksListProvider._(
        argument: (category: category, format: format, sort: sort),
        from: this,
      );

  @override
  String toString() => r'booksListProvider';
}

abstract class _$BooksList extends $AsyncNotifier<List<Book>> {
  late final _$args =
      ref.$arg as ({String? category, String? format, String? sort});
  String? get category => _$args.category;
  String? get format => _$args.format;
  String? get sort => _$args.sort;

  FutureOr<List<Book>> build({String? category, String? format, String? sort});
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<Book>>, List<Book>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Book>>, List<Book>>,
              AsyncValue<List<Book>>,
              Object?,
              Object?
            >;
    element.handleCreate(
      ref,
      () => build(
        category: _$args.category,
        format: _$args.format,
        sort: _$args.sort,
      ),
    );
  }
}
