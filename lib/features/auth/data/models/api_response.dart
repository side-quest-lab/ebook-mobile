class ApiResponse<T> {
  final StatusObject status;
  final T? data;

  const ApiResponse({required this.status, this.data});

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? dataParser,
  ) {
    return ApiResponse<T>(
      status: StatusObject.fromJson(json['status'] as Map<String, dynamic>),
      data: dataParser != null && json['data'] != null
          ? dataParser(json['data'])
          : null,
    );
  }

  Map<String, dynamic> toJson(Object? Function(T)? dataSerializer) {
    return <String, dynamic>{
      'status': status.toJson(),
      if (data != null && dataSerializer != null)
        'data': dataSerializer(data as T),
    };
  }
}

class StatusObject {
  final String code;
  final String message;
  final String? requestId;
  final int? requestTime;

  const StatusObject({
    required this.code,
    required this.message,
    this.requestId,
    this.requestTime,
  });

  factory StatusObject.fromJson(Map<String, dynamic> json) {
    return StatusObject(
      code: json['code'] as String,
      message: json['message'] as String,
      requestId: json['request_id'] as String?,
      requestTime: json['request_time'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'code': code,
      'message': message,
      if (requestId != null) 'request_id': requestId,
      if (requestTime != null) 'request_time': requestTime,
    };
  }
}
