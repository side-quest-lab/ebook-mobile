import 'package:e_book_library/core/constants/api_constants.dart';
import 'package:e_book_library/core/network/api_envelope.dart';
import 'package:e_book_library/core/network/dio_client.dart';
import 'package:e_book_library/core/network/pagination.dart';
import 'package:e_book_library/features/borrow/domain/entities/borrow.dart';
import 'package:e_book_library/features/borrow/domain/entities/borrow_limits.dart';

class BorrowApi {
  BorrowApi(this._dio);

  final DioClient _dio;

  Future<ApiEnvelope<Borrow>> getBorrow(String id) {
    return _dio.send<Borrow>(
      () => _dio.raw.get<dynamic>(ApiConstants.borrowById(id)),
      parseData: (dynamic raw) =>
          Borrow.fromJson((raw as Map).cast<String, dynamic>()),
    );
  }

  Future<ApiEnvelope<BorrowLimits>> getLimits() {
    return _dio.send<BorrowLimits>(
      () => _dio.raw.get<dynamic>(ApiConstants.borrowLimits),
      parseData: (dynamic raw) =>
          BorrowLimits.fromJson((raw as Map).cast<String, dynamic>()),
    );
  }

  Future<ApiEnvelope<Paged<Borrow>>> getActive({
    int offset = 0,
    int limit = 20,
  }) {
    return _dio.send<Paged<Borrow>>(
      () => _dio.raw.get<dynamic>(
        ApiConstants.activeBorrows,
        queryParameters: <String, dynamic>{'offset': offset, 'limit': limit},
      ),
      parseData: (dynamic raw) {
        final List<Borrow> items = raw is List
            ? raw
                .map((dynamic e) =>
                    Borrow.fromJson((e as Map).cast<String, dynamic>()))
                .toList()
            : <Borrow>[];
        return Paged<Borrow>(
          items: items,
          total: items.length,
          limit: limit,
          offset: offset,
        );
      },
    );
  }

  Future<ApiEnvelope<Paged<Borrow>>> getHistory({
    String? status,
    int offset = 0,
    int limit = 20,
  }) {
    final Map<String, dynamic> params = <String, dynamic>{
      'offset': offset,
      'limit': limit,
    };
    if (status != null) params['status'] = status;
    return _dio.send<Paged<Borrow>>(
      () => _dio.raw.get<dynamic>(
        ApiConstants.borrows,
        queryParameters: params,
      ),
      parseData: (dynamic raw) {
        final List<Borrow> items = raw is List
            ? raw
                .map((dynamic e) =>
                    Borrow.fromJson((e as Map).cast<String, dynamic>()))
                .toList()
            : <Borrow>[];
        return Paged<Borrow>(
          items: items,
          total: items.length,
          limit: limit,
          offset: offset,
        );
      },
    );
  }

  Future<ApiEnvelope<Borrow>> createBorrow({
    required String bookId,
    required String formatType,
    String? copyId,
  }) {
    final Map<String, dynamic> body = <String, dynamic>{
      'bookId': bookId,
      'formatType': formatType,
    };
    if (copyId != null && copyId.isNotEmpty) body['copyId'] = copyId;
    return _dio.send<Borrow>(
      () => _dio.raw.post<dynamic>(
        ApiConstants.borrows,
        data: body,
      ),
      parseData: (dynamic raw) =>
          Borrow.fromJson((raw as Map).cast<String, dynamic>()),
    );
  }

  Future<ApiEnvelope<Borrow>> returnBorrow(String id) {
    return _dio.send<Borrow>(
      () => _dio.raw.post<dynamic>(ApiConstants.borrowReturn(id)),
      parseData: (dynamic raw) =>
          Borrow.fromJson((raw as Map).cast<String, dynamic>()),
    );
  }

  Future<ApiEnvelope<Borrow>> renewBorrow(String id) {
    return _dio.send<Borrow>(
      () => _dio.raw.post<dynamic>(ApiConstants.borrowRenew(id)),
      parseData: (dynamic raw) =>
          Borrow.fromJson((raw as Map).cast<String, dynamic>()),
    );
  }
}
