import 'package:e_book_library/features/borrow/domain/entities/scan_result.dart';

abstract class ScanRepository {
  Future<ScanResult> scan(String code);
}
