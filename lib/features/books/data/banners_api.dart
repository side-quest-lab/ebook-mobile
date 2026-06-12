import 'package:e_book_library/core/constants/api_constants.dart';
import 'package:e_book_library/core/network/api_envelope.dart';
import 'package:e_book_library/core/network/dio_client.dart';
import 'package:e_book_library/features/books/domain/entities/banner.dart';

class BannersApi {
  BannersApi(this._dio);

  final DioClient _dio;

  Future<ApiEnvelope<List<Banner>>> getActive() {
    return _dio.send<List<Banner>>(
      () => _dio.raw.get<dynamic>(ApiConstants.banners),
      parseData: (dynamic raw) {
        if (raw is List) {
          return raw
              .map((dynamic e) =>
                  Banner.fromJson((e as Map).cast<String, dynamic>()))
              .toList();
        }
        return <Banner>[];
      },
    );
  }
}
