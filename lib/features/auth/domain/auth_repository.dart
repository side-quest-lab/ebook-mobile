import '../../../../core/network/api_error.dart';
import 'entities/auth_session.dart';
import 'entities/user.dart';

typedef AuthResult = ({User user, AuthSession session});

abstract class AuthRepository {
  Future<AuthResult> login({required String email, required String password});

  Future<AuthSession> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  });

  Future<AuthSession> refresh();

  Future<User> me();

  Future<void> logout();

  Future<bool> tryRestoreSession();

  ApiFailure mapError(Object error);
}
