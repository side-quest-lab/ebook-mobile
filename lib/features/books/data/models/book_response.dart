import 'package:e_book_library/shared/domain/entities/entities.dart';

class BookResponse {
  final String id;
  final String title;
  final String author;
  final String? coverUrl;
  final String? description;
  final String? isbn;
  final int? pageCount;
  final String? publishedDate;
  final String? publisher;
  final String? language;
  final double rating;
  final int ratingCount;
  final List<String> formats;
  final String status;
  final int availableCopies;
  final int totalCopies;
  final String? pdfUrl;
  final String? audioUrl;
  final int? durationMinutes;
  final String? narrator;
  final String? shelfLocation;
  final String? summary;
  final List<String> keyPoints;
  final List<String> categoryNames;
  final String createdAt;
  final String updatedAt;

  const BookResponse({
    required this.id,
    required this.title,
    required this.author,
    this.coverUrl,
    this.description,
    this.isbn,
    this.pageCount,
    this.publishedDate,
    this.publisher,
    this.language,
    required this.rating,
    required this.ratingCount,
    required this.formats,
    required this.status,
    required this.availableCopies,
    required this.totalCopies,
    this.pdfUrl,
    this.audioUrl,
    this.durationMinutes,
    this.narrator,
    this.shelfLocation,
    this.summary,
    required this.keyPoints,
    required this.categoryNames,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BookResponse.fromJson(Map<String, dynamic> json) {
    return BookResponse(
      id: json['id'] as String,
      title: json['title'] as String,
      author: json['author'] as String,
      coverUrl: json['cover_url'] as String?,
      description: json['description'] as String?,
      isbn: json['isbn'] as String?,
      pageCount: json['page_count'] as int?,
      publishedDate: json['published_date'] as String?,
      publisher: json['publisher'] as String?,
      language: json['language'] as String?,
      rating: (json['rating'] as num).toDouble(),
      ratingCount: json['rating_count'] as int? ?? 0,
      formats: (json['formats'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      status: json['status'] as String? ?? 'available',
      availableCopies: json['available_copies'] as int? ?? 0,
      totalCopies: json['total_copies'] as int? ?? 0,
      pdfUrl: json['pdf_url'] as String?,
      audioUrl: json['audio_url'] as String?,
      durationMinutes: json['duration_minutes'] as int?,
      narrator: json['narrator'] as String?,
      shelfLocation: json['shelf_location'] as String?,
      summary: json['summary'] as String?,
      keyPoints: (json['key_points'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      categoryNames: (json['category_names'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
    );
  }

  Book toEntity() {
    return Book(
      id: id,
      title: title,
      author: author,
      coverUrl: coverUrl ?? '',
      description: description,
      rating: rating,
      ratingCount: ratingCount,
      formats: formats.map(_parseFormat).toList(),
      categories: categoryNames,
      isbn: isbn,
      publisher: publisher,
      publishYear: publishedDate != null
          ? int.tryParse(publishedDate!.substring(0, 4))
          : null,
      language: language,
      pageCount: pageCount,
      pdfUrl: pdfUrl,
      duration: durationMinutes != null
          ? Duration(minutes: durationMinutes!)
          : null,
      narrator: narrator,
      audioUrl: audioUrl,
      shelfLocation: shelfLocation,
      availableCopies: availableCopies,
      totalCopies: totalCopies,
      status: _parseStatus(status),
      summary: summary,
      keyPoints: keyPoints,
    );
  }

  static BookFormat _parseFormat(String format) {
    switch (format.toLowerCase()) {
      case 'physical':
        return BookFormat.physical;
      case 'pdf':
        return BookFormat.pdf;
      case 'audiobook':
        return BookFormat.audiobook;
      default:
        return BookFormat.physical;
    }
  }

  static BookStatus _parseStatus(String status) {
    switch (status.toLowerCase()) {
      case 'available':
        return BookStatus.available;
      case 'borrowed':
        return BookStatus.borrowed;
      case 'overdue':
        return BookStatus.overdue;
      case 'reserved':
        return BookStatus.reserved;
      case 'reading':
        return BookStatus.reading;
      default:
        return BookStatus.available;
    }
  }
}
