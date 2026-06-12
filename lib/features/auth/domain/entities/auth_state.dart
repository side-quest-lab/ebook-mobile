import '../../../../core/network/api_error.dart';
import 'auth_session.dart';
import 'user.dart';

sealed class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class Authenticated extends AuthState {
  const Authenticated({required this.user, required this.session});
  final User user;
  final AuthSession session;
}

class Unauthenticated extends AuthState {
  const Unauthenticated({
    this.message,
    this.fieldErrors = const <String, String>{},
  });
  final String? message;
  final Map<String, String> fieldErrors;
}

class AuthError extends AuthState {
  const AuthError(this.failure);
  final ApiFailure failure;
}
