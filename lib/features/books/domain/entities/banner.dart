import 'package:equatable/equatable.dart';

class Banner extends Equatable {
  const Banner({
    required this.id,
    required this.title,
    this.subtitle,
    required this.imageUrl,
    this.bookId,
    this.actionUrl,
    this.displayOrder = 0,
    this.isActive = true,
  });

  final String id;
  final String title;
  final String? subtitle;
  final String imageUrl;
  final String? bookId;
  final String? actionUrl;
  final int displayOrder;
  final bool isActive;

  factory Banner.fromJson(Map<String, dynamic> json) {
    return Banner(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      subtitle: json['subtitle'] as String?,
      imageUrl: (json['imageUrl'] as String?) ?? '',
      bookId: json['bookId'] as String?,
      actionUrl: json['actionUrl'] as String?,
      displayOrder: (json['displayOrder'] as num?)?.toInt() ?? 0,
      isActive: (json['isActive'] as bool?) ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'imageUrl': imageUrl,
      'bookId': bookId,
      'actionUrl': actionUrl,
      'displayOrder': displayOrder,
      'isActive': isActive,
    };
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        title,
        subtitle,
        imageUrl,
        bookId,
        actionUrl,
        displayOrder,
        isActive,
      ];
}
