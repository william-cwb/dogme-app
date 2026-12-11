import 'package:flutter/foundation.dart';

import '../../../utils/result.dart';
import '../../services/api/model/notification_models.dart';

/// Contrato do repositório de notificações no padrão do Flutter Compass App.
abstract class NotificationRepository extends ChangeNotifier {
  List<AppNotification> get items;
  int get unreadCount;
  NotificationFilter get filter;
  bool get hasMore;

  Future<Result<void>> loadNotifications({
    NotificationFilter? filter,
  });

  Future<Result<void>> loadMore();

  Future<Result<int>> refreshUnreadCount();

  Future<Result<AppNotification>> markAsRead(String notificationId);

  Future<Result<void>> markAllAsRead();

  void clear();
}
