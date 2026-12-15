import '../../core/network/api_client.dart';

enum BookFormat {
  pdf('pdf', 'PDF'),
  audiobook('audiobook', 'Audiobook'),
  physical('physical', 'Physical');

  const BookFormat(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static BookFormat? tryParse(String raw) {
    final normalized = raw.toLowerCase();
    for (final format in values) {
      if (format.apiValue == normalized) return format;
    }
    return null;
  }
}

String formatLabel(String format) {
  if (BookFormat.tryParse(format) case final known?) return known.label;
  if (format.isEmpty) return format;
  return '${format[0].toUpperCase()}${format.substring(1)}';
}

List<String> _stringList(Object? value) => [
  if (value is List<Object?>)
    for (final item in value)
      if (item is String) item,
];

class CategoryItem {
  const CategoryItem({
    required this.id,
    required this.name,
    this.bookCount = 0,
  });

  final String id;
  final String name;
  final int bookCount;

  static CategoryItem? fromJson(Object? data) {
    if (data case {'id': final String id, 'name': final String name}) {
      return CategoryItem(
        id: id,
        name: name,
        bookCount: (data['book_count'] as num?)?.toInt() ?? 0,
      );
    }
    return null;
  }
}

class BannerItem {
  const BannerItem({
    required this.id,
    required this.title,
    this.subtitle,
    required this.imageUrl,
    this.bookId,
    this.displayOrder = 0,
  });

  final String id;
  final String title;
  final String? subtitle;
  final String imageUrl;
  final String? bookId;
  final int displayOrder;

  bool get isActionable => bookId != null && bookId!.isNotEmpty;

  static BannerItem? fromJson(Object? data) {
    if (data case {
      'id': final String id,
      'title': final String title,
      'image_url': final String imageUrl,
    }) {
      return BannerItem(
        id: id,
        title: title,
        subtitle: data['subtitle'] as String?,
        imageUrl: imageUrl,
        bookId: data['book_id'] as String?,
        displayOrder: (data['display_order'] as num?)?.toInt() ?? 0,
      );
    }
    return null;
  }
}

class BookItem {
  const BookItem({
    required this.id,
    required this.title,
    required this.author,
    this.coverUrl,
    this.rating = 0,
    this.ratingCount = 0,
    this.formats = const [],
    this.status = '',
    this.availableCopies = 0,
  });

  final String id;
  final String title;
  final String author;
  final String? coverUrl;
  final double rating;
  final int ratingCount;
  final List<String> formats;
  final String status;
  final int availableCopies;

  bool get available =>
      status == 'available' || (status.isEmpty && availableCopies > 0);

  String get formatsSummary => formats.map(formatLabel).join(', ');

  static BookItem? fromJson(Object? data) {
    if (data case {
      'id': final String id,
      'title': final String title,
      'author': final String author,
    }) {
      return BookItem(
        id: id,
        title: title,
        author: author,
        coverUrl: data['cover_url'] as String?,
        rating: (data['rating'] as num?)?.toDouble() ?? 0,
        ratingCount: (data['rating_count'] as num?)?.toInt() ?? 0,
        formats: _stringList(data['formats']),
        status: data['status'] as String? ?? '',
        availableCopies: (data['available_copies'] as num?)?.toInt() ?? 0,
      );
    }
    return null;
  }
}

class BookDetail {
  const BookDetail({required this.item, this.description, this.shelfLocation});

  final BookItem item;
  final String? description;
  final String? shelfLocation;

  static BookDetail fromJson(Object? data) {
    final item = BookItem.fromJson(data);
    if (item == null || data is! Json) {
      throw const ApiFailure(
        'RESPONSE_ERROR',
        'Couldn’t read the book details.',
      );
    }
    return BookDetail(
      item: item,
      description: data['description'] as String?,
      shelfLocation: data['shelf_location'] as String?,
    );
  }
}

class BookSummary {
  const BookSummary({
    required this.id,
    required this.title,
    this.summary,
    this.keyPoints = const [],
  });

  final String id;
  final String title;
  final String? summary;
  final List<String> keyPoints;

  static BookSummary fromJson(Object? data) {
    if (data case {'id': final String id, 'title': final String title}) {
      return BookSummary(
        id: id,
        title: title,
        summary: data['summary'] as String?,
        keyPoints: _stringList(data['key_points']),
      );
    }
    throw const ApiFailure('RESPONSE_ERROR', 'Couldn’t read the book summary.');
  }
}

class BookReview {
  const BookReview({
    required this.id,
    required this.bookId,
    required this.userName,
    required this.rating,
    this.content,
  });

  final String id;
  final String bookId;
  final String userName;
  final int rating;
  final String? content;

  static BookReview? fromJson(Object? data) {
    if (data case {'id': final String id, 'rating': final num rating}) {
      return BookReview(
        id: id,
        bookId: data['book_id'] as String? ?? '',
        userName: data['user_name'] as String? ?? 'Reader',
        rating: rating.toInt(),
        content: data['content'] as String?,
      );
    }
    return null;
  }
}

class ReadingProgressItem {
  const ReadingProgressItem({
    required this.progressId,
    required this.bookId,
    required this.title,
    required this.author,
    this.coverUrl,
    this.progressPercent = 0,
    this.currentPage = 0,
    this.currentChapter,
  });

  final String progressId;
  final String bookId;
  final String title;
  final String author;
  final String? coverUrl;
  final double progressPercent;
  final int currentPage;
  final int? currentChapter;

  String get progressLabel {
    if (currentChapter != null && currentChapter! > 0) {
      return 'Chapter $currentChapter · ${progressPercent.round()}%';
    }
    if (currentPage > 0) {
      return 'Page $currentPage · ${progressPercent.round()}%';
    }
    return '${progressPercent.round()}% complete';
  }

  static ReadingProgressItem? fromJson(Object? data) {
    if (data case {
      'progress_id': final String progressId,
      'book_id': final String bookId,
    }) {
      return ReadingProgressItem(
        progressId: progressId,
        bookId: bookId,
        title: data['title'] as String? ?? '',
        author: data['author'] as String? ?? '',
        coverUrl: data['cover_url'] as String?,
        progressPercent: (data['progress_percent'] as num?)?.toDouble() ?? 0,
        currentPage: (data['current_page'] as num?)?.toInt() ?? 0,
        currentChapter: (data['current_chapter'] as num?)?.toInt(),
      );
    }
    return null;
  }
}
