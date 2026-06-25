import 'package:equatable/equatable.dart';

import 'package:e_book_library/core/network/api_error.dart';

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
      'bookId': bookId,
      'title': title,
      'author': author,
      'coverUrl': coverUrl,
      'description': description,
      'progressPercent': progressPercent,
      'currentPage': currentPage,
      'totalPages': totalPages,
      'currentChapter': currentChapter,
      'lastReadAt': lastReadAt,
    };
  }

  factory ContinueReadingItem.fromJson(Map<String, dynamic> json) {
    if (!json.containsKey('title') || json['title'] is! String) {
      throw const ApiFailure(
        code: 'VALIDATION_ERROR',
        message: 'title must be a string',
      );
    }
    if (!json.containsKey('author') || json['author'] is! String) {
      throw const ApiFailure(
        code: 'VALIDATION_ERROR',
        message: 'author must be a string',
      );
    }

    return ContinueReadingItem(
      bookId: (json['bookId'] as String?) ?? '',
      title: json['title'] as String,
      author: json['author'] as String,
      coverUrl: json['coverUrl'] as String?,
      description: json['description'] as String?,
      progressPercent: (json['progressPercent'] as num?)?.toDouble() ?? 0.0,
      currentPage: (json['currentPage'] as num?)?.toInt() ?? 0,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 0,
      currentChapter: (json['currentChapter'] as num?)?.toInt(),
      lastReadAt: json['lastReadAt'] as String?,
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
