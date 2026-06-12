import 'package:equatable/equatable.dart';

class Category extends Equatable {
  const Category({
    required this.id,
    required this.name,
    this.icon,
    this.bookCount = 0,
  });

  final String id;
  final String name;
  final String? icon;
  final int bookCount;

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      icon: json['icon'] as String?,
      bookCount: (json['bookCount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'icon': icon,
      'bookCount': bookCount,
    };
  }

  @override
  List<Object?> get props => <Object?>[id, name, icon, bookCount];
}
