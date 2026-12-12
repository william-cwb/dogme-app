import '../../../utils/result.dart';
import 'base_api_client.dart';
import 'model/notification_models.dart';

/// Cliente HTTP de notificações conectado aos endpoints `/api/notifications`.
class NotificationApiClient extends BaseApiClient {
  NotificationApiClient({
    super.baseUrl,
    super.clientFactory,
    super.localeProvider,
  });

  Future<Result<NotificationsPageResponse>> fetchNotifications(
    String token, {
    NotificationFilter status = NotificationFilter.all,
    int page = 1,
    int perPage = 15,
  }) {
    return requestJson<NotificationsPageResponse>(
      method: 'GET',
      path: '/notifications',
      token: token,
      queryParameters: {
        'status': status.apiValue,
        'page': '$page',
        'per_page': '$perPage',
      },
      onSuccess: (body, _) {
        final decoded = tryDecodeMap(body);
        if (decoded == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(NotificationsPageResponse.fromJson(decoded));
      },
    );
  }

  Future<Result<int>> fetchUnreadCount(String token) {
    return requestJson<int>(
      method: 'GET',
      path: '/notifications/unread-count',
      token: token,
      onSuccess: (body, _) {
        final decoded = tryDecodeMap(body);
        final count = (decoded?['unread_count'] as num?)?.toInt() ?? 0;
        return Result.ok(count);
      },
    );
  }

  Future<Result<AppNotification>> markAsRead(
    String token,
    String notificationId,
  ) {
    return requestJson<AppNotification>(
      method: 'PATCH',
      path: '/notifications/$notificationId/read',
      token: token,
      onSuccess: (body, _) {
        final payload = unwrapResourceMap(body);
        if (payload == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(AppNotification.fromJson(payload));
      },
    );
  }

  Future<Result<int>> markAllAsRead(String token) {
    return requestJson<int>(
      method: 'PATCH',
      path: '/notifications/read-all',
      token: token,
      onSuccess: (body, _) {
        final decoded = tryDecodeMap(body);
        final markedCount = (decoded?['marked_count'] as num?)?.toInt() ?? 0;
        return Result.ok(markedCount);
      },
    );
  }
}
