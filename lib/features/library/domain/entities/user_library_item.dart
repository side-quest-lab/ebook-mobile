import 'package:equatable/equatable.dart';

import 'package:e_book_library/core/network/api_error.dart';

class UserLibraryItem extends Equatable {
  const UserLibraryItem({
    required this.id,
    required this.bookId,
    required this.shelfType,
    required this.addedAt,
    this.title,
    this.author,
    this.coverUrl,
  });

  final String id;
  final String bookId;
  final String shelfType;
  final String addedAt;
  final String? title;
  final String? author;
  final String? coverUrl;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'bookId': bookId,
      'shelfType': shelfType,
      'addedAt': addedAt,
      'title': title,
      'author': author,
      'coverUrl': coverUrl,
    };
  }

  factory UserLibraryItem.fromJson(Map<String, dynamic> json) {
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

    return UserLibraryItem(
      id: (json['id'] as String?) ?? '',
      bookId: (json['bookId'] as String?) ?? '',
      shelfType: (json['shelfType'] as String?) ?? '',
      addedAt: (json['addedAt'] as String?) ?? '',
      title: json['title'] as String?,
      author: json['author'] as String?,
      coverUrl: json['coverUrl'] as String?,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        bookId,
        shelfType,
        addedAt,
        title,
        author,
        coverUrl,
      ];
}
