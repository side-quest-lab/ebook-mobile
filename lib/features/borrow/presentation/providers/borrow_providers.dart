import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:e_book_library/core/network/pagination.dart';
import 'package:e_book_library/features/borrow/data/borrow_repository_impl.dart';
import 'package:e_book_library/features/borrow/data/scan_repository_impl.dart';
import 'package:e_book_library/features/borrow/domain/borrow_repository.dart';
import 'package:e_book_library/features/borrow/domain/entities/borrow.dart';
import 'package:e_book_library/features/borrow/domain/entities/borrow_limits.dart';
import 'package:e_book_library/features/borrow/domain/entities/scan_result.dart';
import 'package:e_book_library/features/borrow/domain/scan_repository.dart';
import 'package:e_book_library/features/books/presentation/providers/books_providers.dart';
import 'package:e_book_library/shared/data/api/api_providers.dart';
import 'package:e_book_library/shared/data/cache/cache_service.dart';

final Provider<BorrowRepository> borrowRepositoryProvider =
    Provider<BorrowRepository>((Ref ref) {
  return BorrowRepositoryImpl(
    dioClient: ref.watch(dioClientProvider),
    cache: const CacheService(),
  );
});

final Provider<ScanRepository> scanRepositoryProvider =
    Provider<ScanRepository>((Ref ref) {
  return ScanRepositoryImpl(
    dioClient: ref.watch(dioClientProvider),
  );
});

final FutureProvider<BorrowLimits> borrowLimitsProvider =
    FutureProvider<BorrowLimits>((Ref ref) {
  return ref.watch(borrowRepositoryProvider).getLimits();
});

final FutureProvider<Paged<Borrow>> activeBorrowsProvider =
    FutureProvider<Paged<Borrow>>((Ref ref) {
  return ref.watch(borrowRepositoryProvider).getActive();
});

final borrowByIdProvider = FutureProvider.family<Borrow, String>(
    (Ref ref, String borrowId) {
  return ref.watch(borrowRepositoryProvider).getBorrow(borrowId);
});

final borrowHistoryProvider =
    FutureProvider.family<Paged<Borrow>, String?>(
        (Ref ref, String? status) {
  return ref.watch(borrowRepositoryProvider).getHistory(status: status);
});

final Provider<Future<Borrow> Function({
  required String bookId,
  required String formatType,
  String? copyId,
})> createBorrowProvider = Provider<
    Future<Borrow> Function({
      required String bookId,
      required String formatType,
      String? copyId,
    })>((Ref ref) {
  return ({
    required String bookId,
    required String formatType,
    String? copyId,
  }) async {
    final BorrowRepository repo = ref.read(borrowRepositoryProvider);
    final Borrow borrow = await repo.createBorrow(
      bookId: bookId,
      formatType: formatType,
      copyId: copyId,
    );
    ref.invalidate(activeBorrowsProvider);
    ref.invalidate(borrowLimitsProvider);
    ref.invalidate(borrowHistoryProvider(null));
    ref.invalidate(bookDetailProvider(bookId));
    return borrow;
  };
});

final Provider<Future<Borrow> Function(String borrowId)> returnBorrowProvider =
    Provider<Future<Borrow> Function(String borrowId)>(
        (Ref ref) {
  return (String borrowId) async {
    final BorrowRepository repo = ref.read(borrowRepositoryProvider);
    final Borrow borrow = await repo.returnBorrow(borrowId);
    ref.invalidate(activeBorrowsProvider);
    ref.invalidate(borrowLimitsProvider);
    ref.invalidate(borrowHistoryProvider(null));
    ref.invalidate(borrowByIdProvider(borrowId));
    return borrow;
  };
});

final Provider<Future<Borrow> Function(String borrowId)> renewBorrowProvider =
    Provider<Future<Borrow> Function(String borrowId)>(
        (Ref ref) {
  return (String borrowId) async {
    final BorrowRepository repo = ref.read(borrowRepositoryProvider);
    final Borrow borrow = await repo.renewBorrow(borrowId);
    ref.invalidate(activeBorrowsProvider);
    ref.invalidate(borrowHistoryProvider(null));
    ref.invalidate(borrowByIdProvider(borrowId));
    return borrow;
  };
});

final Provider<Future<ScanResult> Function(String code)> scanProvider =
    Provider<Future<ScanResult> Function(String code)>(
        (Ref ref) {
  return (String code) async {
    final ScanRepository repo = ref.read(scanRepositoryProvider);
    return repo.scan(code);
  };
});
