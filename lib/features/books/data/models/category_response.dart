import 'package:e_book_library/shared/domain/entities/entities.dart';

class CategoryResponse {
  final String id;
  final String name;
  final String? icon;
  final int bookCount;

  const CategoryResponse({
    required this.id,
    required this.name,
    this.icon,
    required this.bookCount,
  });

  factory CategoryResponse.fromJson(Map<String, dynamic> json) {
    return CategoryResponse(
      id: json['id'] as String,
      name: json['name'] as String,
      icon: json['icon'] as String?,
      bookCount: json['book_count'] as int? ?? 0,
    );
  }

  Category toEntity() {
    return Category(
      id: id,
      name: name,
      icon: icon,
      bookCount: bookCount,
    );
  }
}
