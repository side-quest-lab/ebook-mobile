import 'package:e_book_library/core/constants/api_constants.dart';
import 'package:e_book_library/core/network/api_envelope.dart';
import 'package:e_book_library/core/network/dio_client.dart';
import 'package:e_book_library/core/network/pagination.dart';
import 'package:e_book_library/features/notifications/domain/entities/notification.dart';
import 'package:e_book_library/features/notifications/domain/entities/unread_count.dart';

class NotificationsApi {
  NotificationsApi(this._dio);

  final DioClient _dio;

  Future<ApiEnvelope<Paged<Notification>>> list({
    bool unread = false,
    int offset = 0,
    int limit = 20,
  }) {
    final Map<String, dynamic> params = <String, dynamic>{
      'unread': unread,
      'offset': offset,
      'limit': limit,
    };
    return _dio.send<Paged<Notification>>(
      () => _dio.raw.get<dynamic>(
        ApiConstants.notifications,
        queryParameters: params,
      ),
      parseData: (dynamic raw) {
        final List<Notification> items = raw is List
            ? raw
                .map((dynamic e) => Notification.fromJson(
                      (e as Map).cast<String, dynamic>(),
                    ))
                .toList()
            : <Notification>[];
        return Paged<Notification>(
          items: items,
          total: items.length,
          limit: limit,
          offset: offset,
        );
      },
    );
  }

  Future<ApiEnvelope<UnreadCount>> getUnreadCount() {
    return _dio.send<UnreadCount>(
      () => _dio.raw.get<dynamic>(ApiConstants.unreadNotifications),
      parseData: (dynamic raw) =>
          UnreadCount.fromJson((raw as Map).cast<String, dynamic>()),
    );
  }

  Future<ApiEnvelope<Notification>> markRead(String id) {
    return _dio.send<Notification>(
      () => _dio.raw.patch<dynamic>(ApiConstants.notificationRead(id)),
      parseData: (dynamic raw) =>
          Notification.fromJson((raw as Map).cast<String, dynamic>()),
    );
  }

  Future<ApiEnvelope<void>> markAllRead() {
    return _dio.send<void>(
      () => _dio.raw.post<dynamic>(ApiConstants.readAllNotifications),
      parseData: (_) {},
    );
  }

  Future<ApiEnvelope<void>> delete(String id) {
    return _dio.send<void>(
      () => _dio.raw.delete<dynamic>(ApiConstants.notificationDelete(id)),
      parseData: (_) {},
    );
  }
}
