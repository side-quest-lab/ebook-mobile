// ignore_for_file: prefer_const_literals_to_create_immutables

import 'package:e_book_library/features/auth/domain/entities/user.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('User.fromJson', () {
    test('parses emailVerified=false when explicitly false', () {
      final User user = User.fromJson(<String, dynamic>{
        'id': 'u-1',
        'firstName': 'Jane',
        'lastName': 'Doe',
        'email': 'jane@example.com',
        'emailVerified': false,
      });
      expect(user.emailVerified, isFalse);
    });

    test('defaults emailVerified to true when missing (backward compat)',
        () {
      final User user = User.fromJson(<String, dynamic>{
        'id': 'u-1',
        'firstName': 'Jane',
        'lastName': 'Doe',
        'email': 'jane@example.com',
      });
      expect(user.emailVerified, isTrue);
    });

    test('parses emailVerified=true when explicitly true', () {
      final User user = User.fromJson(<String, dynamic>{
        'id': 'u-1',
        'firstName': 'Jane',
        'lastName': 'Doe',
        'email': 'jane@example.com',
        'emailVerified': true,
      });
      expect(user.emailVerified, isTrue);
    });
  });

  test('User constants are immutable', () {
    const User user = User(
      id: 'u-1',
      firstName: 'Jane',
      lastName: 'Doe',
      email: 'jane@example.com',
    );
    expect(user.emailVerified, isTrue);
  });
}