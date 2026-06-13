import 'package:e_book_library/core/network/api_envelope.dart';
import 'package:e_book_library/core/network/dio_client.dart';
import 'package:e_book_library/features/borrow/data/scan_api.dart';
import 'package:e_book_library/features/borrow/domain/entities/scan_result.dart';
import 'package:e_book_library/features/borrow/domain/scan_repository.dart';

class ScanRepositoryImpl implements ScanRepository {
  ScanRepositoryImpl({required DioClient dioClient}) : _api = ScanApi(dioClient);

  final ScanApi _api;

  @override
  Future<ScanResult> scan(String code) async {
    final ApiEnvelope<ScanResult> envelope = await _api.scan(code: code);
    return envelope.data!;
  }
}
