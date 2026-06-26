import 'package:e_book_library/core/constants/api_constants.dart';
import 'package:e_book_library/core/network/api_envelope.dart';
import 'package:e_book_library/core/network/dio_client.dart';
import 'package:e_book_library/core/network/pagination.dart';
import 'package:e_book_library/features/books/domain/entities/category.dart';

class CategoriesApi {
  CategoriesApi(this._dio);

  final DioClient _dio;

  Future<ApiEnvelope<Paged<Category>>> getAll({
    int offset = 0,
    int limit = 20,
  }) {
    return _dio.send<Paged<Category>>(
      () => _dio.raw.get<dynamic>(
        ApiConstants.categories,
        queryParameters: <String, dynamic>{'offset': offset, 'limit': limit},
      ),
      parseData: (dynamic raw) {
        final List<Category> items = raw is List
            ? raw
                .map((dynamic e) =>
                    Category.fromJson((e as Map).cast<String, dynamic>()))
                .toList()
            : <Category>[];
        return Paged<Category>(
          items: items,
          total: items.length,
          limit: limit,
          offset: offset,
        );
      },
    );
  }
}
