class AuthException implements Exception {
  final String message;
  final String? code;

  const AuthException(this.message, {this.code});

  @override
  String toString() => 'AuthException: $message';
}

class InvalidCredentialsException extends AuthException {
  const InvalidCredentialsException([
    super.message = 'Invalid email or password',
  ]) : super(code: 'UNAUTHORIZED');
}

class EmailAlreadyExistsException extends AuthException {
  const EmailAlreadyExistsException([super.message = 'Email already exists'])
    : super(code: 'VALIDATION_ERROR');
}

class TokenExpiredException extends AuthException {
  const TokenExpiredException([
    super.message = 'Session expired. Please sign in again.',
  ]) : super(code: 'TOKEN_EXPIRED');
}

class NetworkException extends AuthException {
  const NetworkException([
    super.message = 'Network error. Please check your connection.',
  ]) : super(code: 'NETWORK_ERROR');
}
