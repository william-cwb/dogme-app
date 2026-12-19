/// Banner promocional exibido no aplicativo (`GET /api/banners`).
class BannerModel {
  const BannerModel({
    required this.id,
    required this.title,
    this.tenantId,
    this.subtitle,
    this.imageUrl,
    this.placement = 'explore_top',
    this.actionType = 'none',
    this.actionValue,
    this.sortOrder = 0,
  });

  final String id;
  final String? tenantId;
  final String title;
  final String? subtitle;
  final String? imageUrl;
  final String placement;
  final String actionType;
  final String? actionValue;
  final int sortOrder;

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    String? nullableString(dynamic raw) {
      if (raw == null) return null;
      final value = raw.toString().trim();
      return value.isEmpty ? null : value;
    }

    int parseInt(dynamic raw) {
      if (raw is int) return raw;
      if (raw is num) return raw.toInt();
      if (raw is String) return int.tryParse(raw.trim()) ?? 0;
      return 0;
    }

    return BannerModel(
      id: (json['id'] ?? '').toString(),
      tenantId: nullableString(json['tenant_id']),
      title: (json['title'] ?? '').toString(),
      subtitle: nullableString(json['subtitle']),
      imageUrl: nullableString(json['image_url']),
      placement: nullableString(json['placement']) ?? 'explore_top',
      actionType: nullableString(json['action_type']) ?? 'none',
      actionValue: nullableString(json['action_value']),
      sortOrder: parseInt(json['sort_order']),
    );
  }
}
