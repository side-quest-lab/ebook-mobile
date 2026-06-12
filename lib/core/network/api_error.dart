class ApiFailure implements Exception {
  const ApiFailure({
    required this.code,
    required this.message,
    this.fieldErrors = const <String, String>{},
    this.statusCode,
  });

  final String code;
  final String message;
  final Map<String, String> fieldErrors;
  final int? statusCode;

  bool get isUnauthorized => code == 'UNAUTHORIZED';
  bool get isForbidden => code == 'FORBIDDEN';
  bool get isNotFound => code == 'NOT_FOUND';
  bool get isValidation => code == 'VALIDATION_ERROR';

  @override
  String toString() => 'ApiFailure($code): $message';
}

class NetworkFailure extends ApiFailure {
  const NetworkFailure({super.message = 'Network unavailable'})
    : super(code: 'NETWORK');
}

class UnknownFailure extends ApiFailure {
  const UnknownFailure({super.message = 'Unknown error'})
    : super(code: 'UNKNOWN');
}
