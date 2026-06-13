import 'package:equatable/equatable.dart';

class ContinueReadingItem extends Equatable {
  const ContinueReadingItem({
    required this.bookId,
    required this.title,
    required this.author,
    this.coverUrl,
    this.description,
    this.progressPercent = 0.0,
    this.currentPage = 0,
    this.totalPages = 0,
    this.currentChapter,
    this.lastReadAt,
  });

  final String bookId;
  final String title;
  final String author;
  final String? coverUrl;
  final String? description;
  final double progressPercent;
  final int currentPage;
  final int totalPages;
  final int? currentChapter;
  final String? lastReadAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'book_id': bookId,
      'title': title,
      'author': author,
      'cover_url': coverUrl,
      'description': description,
      'progress_percent': progressPercent,
      'current_page': currentPage,
      'total_pages': totalPages,
      'current_chapter': currentChapter,
      'last_read_at': lastReadAt,
    };
  }

  factory ContinueReadingItem.fromJson(Map<String, dynamic> json) {
    return ContinueReadingItem(
      bookId: (json['book_id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      author: (json['author'] as String?) ?? '',
      coverUrl: json['cover_url'] as String?,
      description: json['description'] as String?,
      progressPercent: (json['progress_percent'] as num?)?.toDouble() ?? 0.0,
      currentPage: (json['current_page'] as num?)?.toInt() ?? 0,
      totalPages: (json['total_pages'] as num?)?.toInt() ?? 0,
      currentChapter: (json['current_chapter'] as num?)?.toInt(),
      lastReadAt: json['last_read_at'] as String?,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        bookId,
        title,
        author,
        coverUrl,
        description,
        progressPercent,
        currentPage,
        totalPages,
        currentChapter,
        lastReadAt,
      ];
}
