import 'package:equatable/equatable.dart';

import 'category.dart';

class Book extends Equatable {
  const Book({
    required this.id,
    required this.title,
    required this.author,
    this.coverUrl,
    this.description,
    this.isbn,
    this.pageCount,
    this.publishedDate,
    this.publisher,
    this.language = 'en',
    this.rating = 0.0,
    this.ratingCount = 0,
    this.formats = const <String>[],
    this.status = 'available',
    this.availableCopies = 0,
    this.totalCopies = 0,
    this.durationMinutes,
    this.narrator,
    this.summary,
    this.keyPoints = const <String>[],
    this.categories = const <Category>[],
  });

  final String id;
  final String title;
  final String author;
  final String? coverUrl;
  final String? description;
  final String? isbn;
  final int? pageCount;
  final String? publishedDate;
  final String? publisher;
  final String language;
  final double rating;
  final int ratingCount;
  final List<String> formats;
  final String status;
  final int availableCopies;
  final int totalCopies;
  final int? durationMinutes;
  final String? narrator;
  final String? summary;
  final List<String> keyPoints;
  final List<Category> categories;

  bool get hasPdf => formats.contains('pdf');
  bool get hasAudio => formats.contains('audio');
  bool get isAvailable => status == 'available' && availableCopies > 0;

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      author: (json['author'] as String?) ?? '',
      coverUrl: json['coverUrl'] as String?,
      description: json['description'] as String?,
      isbn: json['isbn'] as String?,
      pageCount: (json['pageCount'] as num?)?.toInt(),
      publishedDate: json['publishedDate'] as String?,
      publisher: json['publisher'] as String?,
      language: (json['language'] as String?) ?? 'en',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      ratingCount: (json['ratingCount'] as num?)?.toInt() ?? 0,
      formats: (json['formats'] as List<dynamic>?)
              ?.map((dynamic e) => e.toString())
              .toList() ??
          <String>[],
      status: (json['status'] as String?) ?? 'available',
      availableCopies: (json['availableCopies'] as num?)?.toInt() ?? 0,
      totalCopies: (json['totalCopies'] as num?)?.toInt() ?? 0,
      durationMinutes: (json['durationMinutes'] as num?)?.toInt(),
      narrator: json['narrator'] as String?,
      summary: json['summary'] as String?,
      keyPoints: (json['keyPoints'] as List<dynamic>?)
              ?.map((dynamic e) => e.toString())
              .toList() ??
          <String>[],
      categories: (json['categories'] as List<dynamic>?)
              ?.map(
                  (dynamic e) => Category.fromJson((e as Map).cast<String, dynamic>()))
              .toList() ??
          <Category>[],
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'author': author,
      'coverUrl': coverUrl,
      'description': description,
      'isbn': isbn,
      'pageCount': pageCount,
      'publishedDate': publishedDate,
      'publisher': publisher,
      'language': language,
      'rating': rating,
      'ratingCount': ratingCount,
      'formats': formats,
      'status': status,
      'availableCopies': availableCopies,
      'totalCopies': totalCopies,
      'durationMinutes': durationMinutes,
      'narrator': narrator,
      'summary': summary,
      'keyPoints': keyPoints,
      'categories': categories.map((Category e) => e.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        title,
        author,
        coverUrl,
        description,
        isbn,
        pageCount,
        publishedDate,
        publisher,
        language,
        rating,
        ratingCount,
        formats,
        status,
        availableCopies,
        totalCopies,
        durationMinutes,
        narrator,
        summary,
        keyPoints,
        categories,
      ];
}
