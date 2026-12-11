import '../../../data/repositories/notifications/notification_repository.dart';
import '../../../data/services/api/model/notification_models.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// ViewModel da central de notificações seguindo o padrão `Command` do Compass App.
class NotificationsViewModel {
  NotificationsViewModel({
    required this._repository,
  }) {
    load = Command1<void, NotificationFilter>(_load);
    loadMore = Command0<void>(_repository.loadMore);
    markAsRead = Command1<AppNotification, String>(_repository.markAsRead);
    markAllAsRead = Command0<void>(_repository.markAllAsRead);
  }

  final NotificationRepository _repository;

  late final Command1<void, NotificationFilter> load;
  late final Command0<void> loadMore;
  late final Command1<AppNotification, String> markAsRead;
  late final Command0<void> markAllAsRead;

  List<AppNotification> get items => _repository.items;
  int get unreadCount => _repository.unreadCount;
  NotificationFilter get filter => _repository.filter;
  bool get hasMore => _repository.hasMore;

  Future<Result<void>> _load(NotificationFilter filter) {
    return _repository.loadNotifications(filter: filter);
  }

  void dispose() {
    load.dispose();
    loadMore.dispose();
    markAsRead.dispose();
    markAllAsRead.dispose();
  }
}
