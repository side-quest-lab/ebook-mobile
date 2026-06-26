import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:e_book_library/core/network/pagination.dart';
import 'package:e_book_library/features/library/data/library_repository_impl.dart';
import 'package:e_book_library/features/library/domain/entities/continue_reading_item.dart';
import 'package:e_book_library/features/library/domain/entities/user_library_item.dart';
import 'package:e_book_library/features/library/domain/library_repository.dart';
import 'package:e_book_library/shared/data/api/api_providers.dart';
import 'package:e_book_library/shared/data/cache/cache_service.dart';

final Provider<LibraryRepository> libraryRepositoryProvider =
    Provider<LibraryRepository>((Ref ref) {
  return LibraryRepositoryImpl(
    dioClient: ref.watch(dioClientProvider),
    cache: const CacheService(),
  );
});

final libraryProvider =
    FutureProvider.family<Paged<UserLibraryItem>, String>(
  (Ref ref, String shelfType) {
    return ref
        .watch(libraryRepositoryProvider)
        .getLibrary(shelfType: shelfType);
  },
);

final FutureProvider<List<ContinueReadingItem>> continueReadingProvider =
    FutureProvider<List<ContinueReadingItem>>((Ref ref) {
  return ref.watch(libraryRepositoryProvider).getContinueReading();
});

final Provider<Future<UserLibraryItem> Function({
  required String bookId,
  required String shelfType,
})> addToLibraryProvider = Provider<
    Future<UserLibraryItem> Function({
      required String bookId,
      required String shelfType,
    })>((Ref ref) {
  return ({
    required String bookId,
    required String shelfType,
  }) async {
    final LibraryRepository repo = ref.read(libraryRepositoryProvider);
    final UserLibraryItem item =
        await repo.addToLibrary(bookId: bookId, shelfType: shelfType);
    ref.invalidate(libraryProvider(shelfType));
    ref.invalidate(continueReadingProvider);
    return item;
  };
});

final Provider<Future<void> Function(String, {required String shelfType})>
    removeFromLibraryProvider =
    Provider<Future<void> Function(String, {required String shelfType})>(
        (Ref ref) {
  return (String bookId, {required String shelfType}) async {
    final LibraryRepository repo = ref.read(libraryRepositoryProvider);
    await repo.removeFromLibrary(bookId, shelfType: shelfType);
    ref.invalidate(libraryProvider(shelfType));
    ref.invalidate(continueReadingProvider);
  };
});

final Provider<Future<void> Function({
  required String bookId,
  int? currentPage,
  int? currentChapter,
  double? progressPercent,
  int? durationSeconds,
  String? status,
})> upsertReadingProgressProvider =
    Provider<Future<void> Function({
      required String bookId,
      int? currentPage,
      int? currentChapter,
      double? progressPercent,
      int? durationSeconds,
      String? status,
    })>((Ref ref) {
  return ({
    required String bookId,
    int? currentPage,
    int? currentChapter,
    double? progressPercent,
    int? durationSeconds,
    String? status,
  }) async {
    final LibraryRepository repo = ref.read(libraryRepositoryProvider);
    await repo.upsertReadingProgress(
      bookId: bookId,
      currentPage: currentPage,
      currentChapter: currentChapter,
      progressPercent: progressPercent,
      durationSeconds: durationSeconds,
      status: status,
    );
    ref.invalidate(continueReadingProvider);
    if (status == 'finished') {
      ref.invalidate(libraryProvider('reading'));
      ref.invalidate(libraryProvider('finished'));
    }
  };
});

final Provider<Future<void> Function({
  required String bookId,
  required Set<String> shelves,
})> setShelvesProvider =
    Provider<Future<void> Function({
      required String bookId,
      required Set<String> shelves,
    })>((Ref ref) {
  return ({
    required String bookId,
    required Set<String> shelves,
  }) async {
    final LibraryRepository repo = ref.read(libraryRepositoryProvider);
    await repo.setShelves(bookId: bookId, shelves: shelves);
    for (final String shelf in <String>[
      'reading',
      'finished',
      'want_to_read',
      'favorites',
    ]) {
      ref.invalidate(libraryProvider(shelf));
    }
    ref.invalidate(continueReadingProvider);
  };
});
