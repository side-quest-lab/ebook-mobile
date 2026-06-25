import 'package:equatable/equatable.dart';

import 'auth_session.dart';
import 'user.dart';

class AuthResponse extends Equatable {
  const AuthResponse({required this.tokens, required this.user});

  final AuthSession tokens;
  final User user;

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      tokens: AuthSession.fromJson(
        (json['tokens'] as Map).cast<String, dynamic>(),
      ),
      user: User.fromJson((json['user'] as Map).cast<String, dynamic>()),
    );
  }

  @override
  List<Object?> get props => <Object?>[tokens, user];
}