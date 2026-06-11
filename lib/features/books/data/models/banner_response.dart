class BannerResponse {
  final String id;
  final String title;
  final String? subtitle;
  final String imageUrl;
  final String? bookId;
  final String? actionUrl;
  final int displayOrder;
  final bool isActive;

  const BannerResponse({
    required this.id,
    required this.title,
    this.subtitle,
    required this.imageUrl,
    this.bookId,
    this.actionUrl,
    required this.displayOrder,
    required this.isActive,
  });

  factory BannerResponse.fromJson(Map<String, dynamic> json) {
    return BannerResponse(
      id: json['id'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String?,
      imageUrl: json['image_url'] as String,
      bookId: json['book_id'] as String?,
      actionUrl: json['action_url'] as String?,
      displayOrder: json['display_order'] as int? ?? 0,
      isActive: json['is_active'] as bool? ?? true,
    );
  }
}
