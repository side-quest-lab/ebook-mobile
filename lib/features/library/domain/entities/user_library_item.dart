import 'package:equatable/equatable.dart';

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
      'book_id': bookId,
      'shelf_type': shelfType,
      'added_at': addedAt,
      'title': title,
      'author': author,
      'cover_url': coverUrl,
    };
  }

  factory UserLibraryItem.fromJson(Map<String, dynamic> json) {
    return UserLibraryItem(
      id: (json['id'] as String?) ?? '',
      bookId: (json['book_id'] as String?) ?? '',
      shelfType: (json['shelf_type'] as String?) ?? '',
      addedAt: (json['added_at'] as String?) ?? '',
      title: json['title'] as String?,
      author: json['author'] as String?,
      coverUrl: json['cover_url'] as String?,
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
