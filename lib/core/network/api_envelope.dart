class ApiStatus {
  const ApiStatus({
    required this.code,
    required this.message,
    this.requestId,
    required this.requestTime,
  });

  final String code;
  final String message;
  final String? requestId;
  final int requestTime;

  factory ApiStatus.fromJson(Map<String, dynamic> json) {
    return ApiStatus(
      code: (json['code'] as String?) ?? 'UNKNOWN',
      message: (json['message'] as String?) ?? '',
      requestId: json['request_id'] as String?,
      requestTime: (json['request_time'] as num?)?.toInt() ?? 0,
    );
  }
}

class ApiMeta {
  const ApiMeta({
    required this.total,
    required this.limit,
    required this.offset,
    this.unreadCount,
  });

  final int total;
  final int limit;
  final int offset;
  final int? unreadCount;

  factory ApiMeta.fromJson(Map<String, dynamic> json) {
    return ApiMeta(
      total: (json['total'] as num?)?.toInt() ?? 0,
      limit: (json['limit'] as num?)?.toInt() ?? 0,
      offset: (json['offset'] as num?)?.toInt() ?? 0,
      unreadCount: (json['unreadCount'] as num?)?.toInt(),
    );
  }

  bool get hasMore => offset + limit < total;
}

class ApiEnvelope<T> {
  const ApiEnvelope({required this.status, this.data, this.meta});

  final ApiStatus status;
  final T? data;
  final ApiMeta? meta;

  factory ApiEnvelope.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic raw) parseData,
  ) {
    final Map<String, dynamic> statusJson =
        (json['status'] as Map?)?.cast<String, dynamic>() ??
        <String, dynamic>{};
    final Map<String, dynamic>? metaJson = (json['meta'] as Map?)
        ?.cast<String, dynamic>();
    return ApiEnvelope<T>(
      status: ApiStatus.fromJson(statusJson),
      data: json['data'] == null ? null : parseData(json['data']),
      meta: metaJson == null ? null : ApiMeta.fromJson(metaJson),
    );
  }
}
