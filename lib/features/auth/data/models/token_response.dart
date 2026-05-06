class TokenResponse {
  final String accessToken;
  final int expiresIn;
  final String refreshToken;
  final int refreshExpiresIn;
  final String tokenType;

  const TokenResponse({
    required this.accessToken,
    required this.expiresIn,
    required this.refreshToken,
    required this.refreshExpiresIn,
    required this.tokenType,
  });

  factory TokenResponse.fromJson(dynamic json) {
    final map = json as Map<String, dynamic>;
    return TokenResponse(
      accessToken: map['access_token'] as String,
      expiresIn: map['expires_in'] as int,
      refreshToken: map['refresh_token'] as String,
      refreshExpiresIn: map['refresh_expires_in'] as int,
      tokenType: map['token_type'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'access_token': accessToken,
      'expires_in': expiresIn,
      'refresh_token': refreshToken,
      'refresh_expires_in': refreshExpiresIn,
      'token_type': tokenType,
    };
  }
}
