import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:e_book_library/features/borrow/domain/entities/borrow_entity.dart';
import 'package:e_book_library/features/borrow/domain/repositories/borrow_repository.dart';
import 'package:e_book_library/features/borrow/data/repositories/borrow_repository_impl.dart';
import 'package:e_book_library/shared/domain/entities/entities.dart' show BookFormat;

part 'borrow_providers.g.dart';

/// Borrow repository provider
@riverpod
BorrowRepository borrowRepository(Ref ref) {
  return BorrowRepositoryImpl();
}

/// Borrow limits state
@riverpod
class BorrowLimits extends _$BorrowLimits {
  @override
  Future<BorrowLimit> build() async {
    final repo = ref.read(borrowRepositoryProvider);
    final result = await repo.getBorrowLimits();
    return result.fold(
      (error) => throw Exception(error),
      (limits) => limits,
    );
  }

  /// Refresh borrow limits
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(borrowRepositoryProvider);
      final result = await repo.getBorrowLimits();
      return result.fold(
        (error) => throw Exception(error),
        (limits) => limits,
      );
    });
  }
}

/// Active borrows state
@riverpod
class ActiveBorrows extends _$ActiveBorrows {
  @override
  Future<List<Borrow>> build() async {
    final repo = ref.read(borrowRepositoryProvider);
    final result = await repo.getActiveBorrows();
    return result.fold(
      (error) => throw Exception(error),
      (borrows) => borrows,
    );
  }

  /// Refresh active borrows
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(borrowRepositoryProvider);
      final result = await repo.getActiveBorrows();
      return result.fold(
        (error) => throw Exception(error),
        (borrows) => borrows,
      );
    });
  }

  /// Add a new borrow to the list
  void addBorrow(Borrow borrow) {
    state.whenData((borrows) {
      state = AsyncValue.data([...borrows, borrow]);
    });
  }

  /// Remove a borrow from the list
  void removeBorrow(String borrowId) {
    state.whenData((borrows) {
      state = AsyncValue.data(
        borrows.where((b) => b.id != borrowId).toList(),
      );
    });
  }
}

/// Borrow book controller
@riverpod
class BorrowBookController extends _$BorrowBookController {
  @override
  Future<Borrow?> build() {
    return Future.value(null);
  }

  /// Borrow a book
  Future<void> borrowBook({
    required String bookId,
    required BookFormat format,
    int? copyId,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(borrowRepositoryProvider);
      final result = await repo.borrowBook(
        bookId: bookId,
        format: format,
        copyId: copyId,
      );

      return result.fold(
        (error) => throw Exception(error),
        (borrow) {
          // Add to active borrows
          ref.read(activeBorrowsProvider.notifier).addBorrow(borrow);
          // Refresh limits
          ref.read(borrowLimitsProvider.notifier).refresh();
          return borrow;
        },
      );
    });
  }

  /// Reset the state
  void reset() {
    state = const AsyncValue.data(null);
  }
}
