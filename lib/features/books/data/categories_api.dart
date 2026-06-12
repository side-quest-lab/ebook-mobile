import 'package:e_book_library/core/constants/api_constants.dart';
import 'package:e_book_library/core/network/api_envelope.dart';
import 'package:e_book_library/core/network/dio_client.dart';
import 'package:e_book_library/features/books/domain/entities/category.dart';

class CategoriesApi {
  CategoriesApi(this._dio);

  final DioClient _dio;

  Future<ApiEnvelope<List<Category>>> getAll() {
    return _dio.send<List<Category>>(
      () => _dio.raw.get<dynamic>(ApiConstants.categories),
      parseData: (dynamic raw) {
        if (raw is List) {
          return raw
              .map((dynamic e) =>
                  Category.fromJson((e as Map).cast<String, dynamic>()))
              .toList();
        }
        return <Category>[];
      },
    );
  }
}
