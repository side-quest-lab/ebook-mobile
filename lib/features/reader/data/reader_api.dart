import 'package:e_book_library/core/constants/api_constants.dart';
import 'package:e_book_library/core/network/api_envelope.dart';
import 'package:e_book_library/core/network/dio_client.dart';
import 'package:e_book_library/features/reader/domain/entities/chapter.dart';
import 'package:e_book_library/features/reader/domain/entities/presigned_url.dart';

class ReaderApi {
  ReaderApi(this._dio);

  final DioClient _dio;

  Future<ApiEnvelope<PresignedUrl>> getPdfUrl(String bookId) {
    return _dio.send<PresignedUrl>(
      () => _dio.raw.get<dynamic>(ApiConstants.bookPdf(bookId)),
      parseData: (dynamic raw) =>
          PresignedUrl.fromJson((raw as Map).cast<String, dynamic>()),
    );
  }

  Future<ApiEnvelope<List<Chapter>>> getChapters(String bookId) {
    return _dio.send<List<Chapter>>(
      () => _dio.raw.get<dynamic>(ApiConstants.bookChapters(bookId)),
      parseData: (dynamic raw) {
        if (raw is List) {
          return raw
              .map((dynamic e) =>
                  Chapter.fromJson((e as Map).cast<String, dynamic>()))
              .toList();
        }
        return <Chapter>[];
      },
    );
  }

  Future<ApiEnvelope<PresignedUrl>> getChapterAudioUrl(
    String bookId,
    String chapterId,
  ) {
    return _dio.send<PresignedUrl>(
      () =>
          _dio.raw.get<dynamic>(ApiConstants.bookAudio(bookId, chapterId)),
      parseData: (dynamic raw) =>
          PresignedUrl.fromJson((raw as Map).cast<String, dynamic>()),
    );
  }
}
