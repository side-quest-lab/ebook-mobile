import 'package:equatable/equatable.dart';
import 'package:e_book_library/features/auth/domain/auth_exceptions.dart';
import 'package:e_book_library/shared/domain/entities/entities.dart';

enum AuthStatus { unauthenticated, authenticated, loading, error }

class AuthState extends Equatable {
  final AuthStatus status;
  final User? user;
  final AuthException? error;

  const AuthState._({required this.status, this.user, this.error});

  const AuthState.unauthenticated()
    : this._(status: AuthStatus.unauthenticated);

  const AuthState.authenticated(User user)
    : this._(status: AuthStatus.authenticated, user: user);

  const AuthState.loading() : this._(status: AuthStatus.loading);

  const AuthState.error(AuthException error)
    : this._(status: AuthStatus.error, error: error);

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isLoading => status == AuthStatus.loading;
  bool get isError => status == AuthStatus.error;

  @override
  List<Object?> get props => [status, user, error];
}
