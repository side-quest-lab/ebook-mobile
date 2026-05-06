import 'package:equatable/equatable.dart';

/// Book format types
enum BookFormat { physical, pdf, audiobook }

/// Book/borrow status
enum BookStatus { available, borrowed, overdue, reserved, reading }

/// User membership tier
enum MembershipTier { free, premium, vip }

/// Book entity
class Book extends Equatable {
  final String id;
  final String title;
  final String author;
  final String? description;
  final String coverUrl;
  final double rating;
  final int ratingCount;
  final List<BookFormat> formats;
  final List<String> categories;
  final String? isbn;
  final String? publisher;
  final int? publishYear;
  final String? language;
  
  // Format-specific
  final int? pageCount;        // PDF
  final String? fileSize;      // PDF
  final String? pdfUrl;        // PDF - local asset or remote URL
  final Duration? duration;    // Audiobook
  final String? narrator;      // Audiobook
  final String? audioUrl;      // Audiobook - local asset or remote URL
  final String? shelfLocation; // Physical
  final int? availableCopies;  // Physical
  final int? totalCopies;      // Physical

  // Status
  final BookStatus status;
  final double? readingProgress;
  final DateTime? dueDate;

  // AI-generated
  final String? summary;
  final List<String>? keyPoints;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.coverUrl,
    required this.rating,
    required this.formats,
    this.description,
    this.ratingCount = 0,
    this.categories = const [],
    this.isbn,
    this.publisher,
    this.publishYear,
    this.language,
    this.pageCount,
    this.fileSize,
    this.pdfUrl,
    this.duration,
    this.narrator,
    this.audioUrl,
    this.shelfLocation,
    this.availableCopies,
    this.totalCopies,
    this.status = BookStatus.available,
    this.readingProgress,
    this.dueDate,
    this.summary,
    this.keyPoints,
  });

  bool get hasPhysical => formats.contains(BookFormat.physical);
  bool get hasPdf => formats.contains(BookFormat.pdf);
  bool get hasAudio => formats.contains(BookFormat.audiobook);
  bool get isAvailable => status == BookStatus.available;
  
  String get formattedDuration {
    if (duration == null) return '';
    final hours = duration!.inHours;
    final minutes = duration!.inMinutes.remainder(60);
    if (hours > 0) return '${hours}h ${minutes}m';
    return '${minutes}m';
  }

  @override
  List<Object?> get props => [id];
}

/// User entity
class User extends Equatable {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String? avatarUrl;
  final MembershipTier tier;
  final DateTime joinDate;
  final List<String> favoriteGenres;
  final int booksRead;
  final int currentStreak;
  final Duration totalReadingTime;

  const User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.avatarUrl,
    this.tier = MembershipTier.free,
    required this.joinDate,
    this.favoriteGenres = const [],
    this.booksRead = 0,
    this.currentStreak = 0,
    this.totalReadingTime = Duration.zero,
  });

  /// Full name for display — backward compatible with old `name` field
  String get name => '$firstName $lastName';

  String get initials {
    if (firstName.isNotEmpty && lastName.isNotEmpty) {
      return '${firstName[0]}${lastName[0]}'.toUpperCase();
    }
    if (firstName.isNotEmpty) {
      return firstName.substring(0, 2).toUpperCase();
    }
    if (lastName.isNotEmpty) {
      return lastName.substring(0, 2).toUpperCase();
    }
    return '??';
  }

  @override
  List<Object?> get props => [id];
}

/// Notification entity
class AppNotification extends Equatable {
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final DateTime timestamp;
  final bool isRead;
  final String? actionUrl;
  final String? imageUrl;

  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.timestamp,
    this.isRead = false,
    this.actionUrl,
    this.imageUrl,
  });

  @override
  List<Object?> get props => [id];
}

enum NotificationType { reminder, newBook, recommendation, system, achievement }

/// Chapter entity for audiobooks
class Chapter extends Equatable {
  final String id;
  final String title;
  final int number;
  final Duration duration;
  final Duration? progress;
  final String? audioUrl;  // Local asset or remote URL

  const Chapter({
    required this.id,
    required this.title,
    required this.number,
    required this.duration,
    this.progress,
    this.audioUrl,
  });

  double get progressPercent {
    if (progress == null) return 0;
    return progress!.inSeconds / duration.inSeconds;
  }

  @override
  List<Object?> get props => [id];
}

/// Review entity
class Review extends Equatable {
  final String id;
  final String userName;
  final String? userAvatar;
  final double rating;
  final String content;
  final DateTime date;
  final int helpfulCount;

  const Review({
    required this.id,
    required this.userName,
    this.userAvatar,
    required this.rating,
    required this.content,
    required this.date,
    this.helpfulCount = 0,
  });

  @override
  List<Object?> get props => [id];
}

/// Category entity
class Category extends Equatable {
  final String id;
  final String name;
  final String? icon;
  final int bookCount;

  const Category({
    required this.id,
    required this.name,
    this.icon,
    this.bookCount = 0,
  });

  @override
  List<Object?> get props => [id];
}

/// Reading stat entry
class ReadingStat extends Equatable {
  final DateTime date;
  final int pagesRead;
  final Duration readingTime;
  final int booksCompleted;

  const ReadingStat({
    required this.date,
    this.pagesRead = 0,
    this.readingTime = Duration.zero,
    this.booksCompleted = 0,
  });

  @override
  List<Object?> get props => [date];
}
