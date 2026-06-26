import 'package:e_book_library/core/network/pagination.dart';
import 'package:e_book_library/features/library/domain/entities/continue_reading_item.dart';
import 'package:e_book_library/features/library/domain/entities/user_library_item.dart';

abstract class LibraryRepository {
  Future<Paged<UserLibraryItem>> getLibrary({
    String? shelfType,
    int offset,
    int limit,
  });

  Future<UserLibraryItem> addToLibrary({
    required String bookId,
    required String shelfType,
  });

  Future<void> removeFromLibrary(
    String bookId, {
    required String shelfType,
  });

  Future<List<ContinueReadingItem>> getContinueReading();

  Future<void> upsertReadingProgress({
    required String bookId,
    int? currentPage,
    int? currentChapter,
    double? progressPercent,
    int? durationSeconds,
    String? status,
  });

  Future<void> setShelves({
    required String bookId,
    required Set<String> shelves,
  });
}
