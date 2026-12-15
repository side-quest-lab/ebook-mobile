import '../../core/network/api_client.dart';
import 'catalog_models.dart';

class CatalogApi {
  const CatalogApi(this._client);

  final ApiClient _client;

  Future<List<CategoryItem>> categories() async => _parseList(
    await _client.request('/api/categories'),
    CategoryItem.fromJson,
  );

  Future<List<BannerItem>> banners() async {
    final list = _parseList(
      await _client.request('/api/banners'),
      BannerItem.fromJson,
    );
    list.sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
    return list;
  }

  Future<List<BookItem>> books({
    int offset = 0,
    int limit = 20,
    String? category,
    BookFormat? format,
    String? status,
    String? sort,
    String? order,
  }) async {
    final path = _withQuery('/api/books', {
      if (offset > 0) 'offset': '$offset',
      'limit': '$limit',
      if (category != null && category.isNotEmpty) 'category': category,
      if (format != null) 'format': format.apiValue,
      if (status != null && status.isNotEmpty) 'status': status,
      if (sort != null && sort.isNotEmpty) 'sort': sort,
      if (order != null && order.isNotEmpty) 'order': order,
    });
    return _parseList(await _client.request(path), BookItem.fromJson);
  }

  Future<List<BookItem>> featured({int offset = 0, int limit = 10}) async {
    final path = _withQuery('/api/books/featured', {
      if (offset > 0) 'offset': '$offset',
      'limit': '$limit',
    });
    return _parseList(await _client.request(path), BookItem.fromJson);
  }

  Future<List<BookItem>> trending({int offset = 0, int limit = 10}) async {
    final path = _withQuery('/api/books/trending', {
      if (offset > 0) 'offset': '$offset',
      'limit': '$limit',
    });
    return _parseList(await _client.request(path), BookItem.fromJson);
  }

  Future<List<BookItem>> search(
    String query, {
    int offset = 0,
    int limit = 20,
    String? category,
    BookFormat? format,
  }) async {
    final path = _withQuery('/api/books/search', {
      'q': query,
      if (offset > 0) 'offset': '$offset',
      'limit': '$limit',
      if (category != null && category.isNotEmpty) 'category': category,
      if (format != null) 'format': format.apiValue,
    });
    return _parseList(await _client.request(path), BookItem.fromJson);
  }

  Future<List<BookItem>> suggestions(String query) async {
    final path = _withQuery('/api/books/search/suggestions', {'q': query});
    return _parseList(await _client.request(path), BookItem.fromJson);
  }

  Future<BookDetail> book(String id) async => BookDetail.fromJson(
    await _client.request('/api/books/${Uri.encodeComponent(id)}'),
  );

  Future<BookSummary> summary(String id) async => BookSummary.fromJson(
    await _client.request('/api/books/${Uri.encodeComponent(id)}/summary'),
  );

  Future<List<BookItem>> similar(String id, {int limit = 10}) async {
    final path = _withQuery('/api/books/${Uri.encodeComponent(id)}/similar', {
      'limit': '$limit',
    });
    return _parseList(await _client.request(path), BookItem.fromJson);
  }

  Future<List<BookReview>> reviews(
    String id, {
    int offset = 0,
    int limit = 20,
  }) async {
    final path = _withQuery('/api/books/${Uri.encodeComponent(id)}/reviews', {
      'offset': '$offset',
      'limit': '$limit',
    });
    return _parseList(await _client.request(path), BookReview.fromJson);
  }

  Future<List<ReadingProgressItem>> continueReading(
    String accessToken, {
    int limit = 5,
  }) async {
    final path = _withQuery('/api/users/continue-reading', {'limit': '$limit'});
    return _parseList(
      await _client.request(path, accessToken: accessToken),
      ReadingProgressItem.fromJson,
    );
  }

  String _withQuery(String path, Map<String, String> query) =>
      Uri(path: path, queryParameters: query.isEmpty ? null : query).toString();

  List<T> _parseList<T>(Object? data, T? Function(Object? item) parse) {
    if (data is! List<Object?>) {
      throw const ApiFailure(
        'RESPONSE_ERROR',
        'Couldn’t read the catalog. Try again.',
      );
    }
    return [for (final item in data) ?parse(item)];
  }
}
