/// Filtro de listagem de notificações aceito por `GET /api/notifications`.
enum NotificationFilter {
  all('all'),
  unread('unread'),
  read('read');

  const NotificationFilter(this.apiValue);

  final String apiValue;
}

/// Modelo de notificação retornado por `NotificationResource` na `dogme-api`.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.data,
    required this.isRead,
    this.readAt,
    this.createdAt,
  });

  final String id;
  final String type;
  final Map<String, dynamic> data;
  final bool isRead;
  final DateTime? readAt;
  final DateTime? createdAt;

  String get title {
    final raw = data['title'] ?? data['subject'];
    if (raw is String && raw.trim().isNotEmpty) {
      return raw.trim();
    }
    return _humanizeType(type);
  }

  String get body {
    final raw = data['message'] ?? data['body'] ?? data['description'];
    if (raw is String && raw.trim().isNotEmpty) {
      return raw.trim();
    }
    return '';
  }

  String? get explicitRoute {
    final raw = data['route'] ?? data['app_route'] ?? data['path'];
    if (raw is String && raw.trim().startsWith('/')) {
      return raw.trim();
    }
    return null;
  }

  String? get contextType {
    final raw = data['context'] ?? data['entity_type'] ?? data['resource_type'];
    return raw is String && raw.trim().isNotEmpty ? raw.trim() : null;
  }

  String? get contextId {
    final raw =
        data['entity_id'] ??
        data['resource_id'] ??
        data['booking_id'] ??
        data['pet_id'] ??
        data['provider_id'] ??
        data['invitation_id'];
    return raw is String && raw.trim().isNotEmpty ? raw.trim() : null;
  }

  AppNotification copyWith({
    bool? isRead,
    DateTime? readAt,
  }) {
    return AppNotification(
      id: id,
      type: type,
      data: data,
      isRead: isRead ?? this.isRead,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt,
    );
  }

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    final readAtRaw = json['read_at'] as String?;
    final createdAtRaw = json['created_at'] as String?;
    final parsedReadAt = readAtRaw != null ? DateTime.tryParse(readAtRaw) : null;

    return AppNotification(
      id: json['id'] as String? ?? '',
      type: json['type'] as String? ?? '',
      data: rawData is Map<String, dynamic> ? rawData : const {},
      isRead: json['is_read'] as bool? ?? parsedReadAt != null,
      readAt: parsedReadAt,
      createdAt: createdAtRaw != null ? DateTime.tryParse(createdAtRaw) : null,
    );
  }

  static String _humanizeType(String rawType) {
    if (rawType.isEmpty) return 'Notification';
    final spaced = rawType
        .replaceAllMapped(
          RegExp(r'([a-z])([A-Z])'),
          (m) => '${m.group(1)} ${m.group(2)}',
        )
        .replaceAll('_', ' ')
        .trim();
    return spaced.isEmpty ? rawType : spaced;
  }
}

class NotificationsPageResponse {
  const NotificationsPageResponse({
    required this.items,
    required this.unreadCount,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  final List<AppNotification> items;
  final int unreadCount;
  final int currentPage;
  final int lastPage;
  final int total;

  bool get hasMore => currentPage < lastPage;

  factory NotificationsPageResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    final items = rawData is List
        ? rawData
              .whereType<Map<String, dynamic>>()
              .map(AppNotification.fromJson)
              .toList()
        : <AppNotification>[];

    final meta = json['meta'];
    final currentPage = meta is Map<String, dynamic>
        ? (meta['current_page'] as num?)?.toInt() ?? 1
        : 1;
    final lastPage = meta is Map<String, dynamic>
        ? (meta['last_page'] as num?)?.toInt() ?? 1
        : 1;
    final total = meta is Map<String, dynamic>
        ? (meta['total'] as num?)?.toInt() ?? items.length
        : items.length;
    final unreadCount = (json['unread_count'] as num?)?.toInt() ?? 0;

    return NotificationsPageResponse(
      items: items,
      unreadCount: unreadCount,
      currentPage: currentPage,
      lastPage: lastPage,
      total: total,
    );
  }
}
