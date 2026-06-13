import 'package:e_book_library/core/constants/api_constants.dart';
import 'package:e_book_library/core/network/api_envelope.dart';
import 'package:e_book_library/core/network/dio_client.dart';
import 'package:e_book_library/features/borrow/domain/entities/scan_result.dart';

class ScanApi {
  ScanApi(this._dio);

  final DioClient _dio;

  Future<ApiEnvelope<ScanResult>> scan({required String code}) {
    return _dio.send<ScanResult>(
      () => _dio.raw.post<dynamic>(
        ApiConstants.scanBook,
        data: <String, dynamic>{'code': code},
      ),
      parseData: (dynamic raw) =>
          ScanResult.fromJson((raw as Map).cast<String, dynamic>()),
    );
  }
}
