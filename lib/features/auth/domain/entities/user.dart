import 'package:equatable/equatable.dart';

import 'membership_tier.dart';

class User extends Equatable {
  const User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.avatarUrl,
    this.tier = MembershipTier.unknown,
    this.emailVerified = true,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String? avatarUrl;
  final MembershipTier tier;
  final bool emailVerified;

  String get fullName {
    final String combined = '$firstName $lastName'.trim();
    return combined.isEmpty ? email : combined;
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: (json['id'] as String?) ?? '',
      firstName: (json['firstName'] as String?) ?? '',
      lastName: (json['lastName'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      avatarUrl: json['avatarUrl'] as String?,
      tier: MembershipTierParser.fromString(json['tier'] as String?),
      emailVerified: json['emailVerified'] as bool? ?? true,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    firstName,
    lastName,
    email,
    avatarUrl,
    tier,
    emailVerified,
  ];
}
