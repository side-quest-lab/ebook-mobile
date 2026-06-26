import '../../../../core/network/api_error.dart';
import 'entities/auth_session.dart';
import 'entities/user.dart';

typedef AuthResult = ({User user, AuthSession session});

abstract class AuthRepository {
  Future<AuthResult> login({required String email, required String password});

  Future<AuthResult> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  });

  Future<AuthSession> refresh();

  Future<User> me();

  Future<void> logout();

  Future<void> forgotPassword(String email);

  Future<void> resetPassword({
    required String token,
    required String newPassword,
  });

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  });

  Future<void> verifyEmail(String token);

  Future<void> resendVerification();

  Future<bool> tryRestoreSession();

  ApiFailure mapError(Object error);
}
