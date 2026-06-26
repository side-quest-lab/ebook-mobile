import 'package:e_book_library/features/borrow/domain/entities/borrow.dart';
import 'package:e_book_library/features/borrow/domain/entities/borrow_limits.dart';

abstract class BorrowRepository {
  Future<Borrow> getBorrow(String id);

  Future<BorrowLimits> getLimits();

  Future<List<Borrow>> getActive();

  Future<List<Borrow>> getHistory({
    String? status,
    int offset,
    int limit,
  });

  Future<Borrow> createBorrow({
    required String bookId,
    required String formatType,
    String? copyId,
  });

  Future<Borrow> returnBorrow(String id);

  Future<Borrow> renewBorrow(String id);
}
