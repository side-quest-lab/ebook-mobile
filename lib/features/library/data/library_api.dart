import 'package:e_book_library/core/constants/api_constants.dart';
import 'package:e_book_library/core/network/api_envelope.dart';
import 'package:e_book_library/core/network/dio_client.dart';
import 'package:e_book_library/features/library/domain/entities/continue_reading_item.dart';
import 'package:e_book_library/features/library/domain/entities/user_library_item.dart';

class LibraryApi {
  LibraryApi(this._dio);

  final DioClient _dio;

  Future<ApiEnvelope<List<UserLibraryItem>>> getLibrary({
    String? shelfType,
    int offset = 0,
    int limit = 20,
  }) {
    final Map<String, dynamic> params = <String, dynamic>{
      'offset': offset,
      'limit': limit,
    };
    if (shelfType != null) params['shelf_type'] = shelfType;
    return _dio.send<List<UserLibraryItem>>(
      () => _dio.raw.get<dynamic>(
        ApiConstants.userLibrary,
        queryParameters: params,
      ),
      parseData: (dynamic raw) {
        if (raw is List) {
          return raw
              .map((dynamic e) =>
                  UserLibraryItem.fromJson((e as Map).cast<String, dynamic>()))
              .toList();
        }
        return <UserLibraryItem>[];
      },
    );
  }

  Future<ApiEnvelope<UserLibraryItem>> addToLibrary({
    required String bookId,
    required String shelfType,
  }) {
    return _dio.send<UserLibraryItem>(
      () => _dio.raw.post<dynamic>(
        ApiConstants.userLibraryItem(bookId),
        data: <String, dynamic>{'shelf_type': shelfType},
      ),
      parseData: (dynamic raw) =>
          UserLibraryItem.fromJson((raw as Map).cast<String, dynamic>()),
    );
  }

  Future<ApiEnvelope<void>> removeFromLibrary(
    String bookId, {
    required String shelfType,
  }) {
    return _dio.send<void>(
      () => _dio.raw.delete<dynamic>(
        ApiConstants.userLibraryItem(bookId),
        queryParameters: <String, dynamic>{'shelf_type': shelfType},
      ),
      parseData: (_) {},
    );
  }

  Future<ApiEnvelope<List<ContinueReadingItem>>> getContinueReading() {
    return _dio.send<List<ContinueReadingItem>>(
      () => _dio.raw.get<dynamic>(ApiConstants.continueReading),
      parseData: (dynamic raw) {
        if (raw is List) {
          return raw
              .map((dynamic e) => ContinueReadingItem.fromJson(
                    (e as Map).cast<String, dynamic>(),
                  ))
              .toList();
        }
        return <ContinueReadingItem>[];
      },
    );
  }
}
