class PresignedUrl {
  const PresignedUrl({
    required this.url,
    this.expiresInSeconds = 0,
  });

  final String url;
  final int expiresInSeconds;

  DateTime get expiresAt =>
      DateTime.now().add(Duration(seconds: expiresInSeconds));

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'url': url,
      'expiresInSeconds': expiresInSeconds,
    };
  }

  factory PresignedUrl.fromJson(Map<String, dynamic> json) {
    return PresignedUrl(
      url: (json['url'] as String?) ?? '',
      expiresInSeconds: (json['expiresInSeconds'] as num?)?.toInt() ?? 0,
    );
  }
}
