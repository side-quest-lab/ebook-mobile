import 'package:equatable/equatable.dart';

class BookListItem extends Equatable {
  const BookListItem({
    required this.id,
    required this.title,
    required this.author,
    this.coverUrl,
    this.rating = 0.0,
    this.ratingCount = 0,
    this.formats = const <String>[],
    this.status = 'available',
  });

  final String id;
  final String title;
  final String author;
  final String? coverUrl;
  final double rating;
  final int ratingCount;
  final List<String> formats;
  final String status;

  bool get hasPdf => formats.contains('pdf');
  bool get hasAudio => formats.contains('audio');
  bool get isAvailable => status == 'available';

  factory BookListItem.fromJson(Map<String, dynamic> json) {
    return BookListItem(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      author: (json['author'] as String?) ?? '',
      coverUrl: json['coverUrl'] as String?,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      ratingCount: (json['ratingCount'] as num?)?.toInt() ?? 0,
      formats: (json['formats'] as List<dynamic>?)
              ?.map((dynamic e) => e.toString())
              .toList() ??
          <String>[],
      status: (json['status'] as String?) ?? 'available',
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'author': author,
      'coverUrl': coverUrl,
      'rating': rating,
      'ratingCount': ratingCount,
      'formats': formats,
      'status': status,
    };
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        title,
        author,
        coverUrl,
        rating,
        ratingCount,
        formats,
        status,
      ];
}
