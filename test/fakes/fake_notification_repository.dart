import 'package:dogme_app/data/repositories/notifications/notification_repository.dart';
import 'package:dogme_app/data/services/api/model/notification_models.dart';
import 'package:dogme_app/utils/result.dart';

class FakeNotificationRepository extends NotificationRepository {
  FakeNotificationRepository({
    List<AppNotification>? initialItems,
    int? initialUnreadCount,
  }) : _allItems = List<AppNotification>.from(initialItems ?? const []),
       _unreadCount =
           initialUnreadCount ??
           (initialItems?.where((n) => !n.isRead).length ?? 0);

  List<AppNotification> _allItems;
  int _unreadCount;
  NotificationFilter _filter = NotificationFilter.all;

  @override
  List<AppNotification> get items {
    return switch (_filter) {
      NotificationFilter.all => List.unmodifiable(_allItems),
      NotificationFilter.unread =>
        List.unmodifiable(_allItems.where((n) => !n.isRead)),
      NotificationFilter.read =>
        List.unmodifiable(_allItems.where((n) => n.isRead)),
    };
  }

  @override
  int get unreadCount => _unreadCount;

  @override
  NotificationFilter get filter => _filter;

  @override
  bool get hasMore => false;

  @override
  Future<Result<void>> loadNotifications({
    NotificationFilter? filter,
  }) async {
    _filter = filter ?? _filter;
    notifyListeners();
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> loadMore() async => const Result.ok(null);

  @override
  Future<Result<int>> refreshUnreadCount() async {
    notifyListeners();
    return Result.ok(_unreadCount);
  }

  @override
  Future<Result<AppNotification>> markAsRead(String notificationId) async {
    final index = _allItems.indexWhere((n) => n.id == notificationId);
    if (index == -1) {
      return const Result.error('Notificação não encontrada.');
    }
    final current = _allItems[index];
    final updated = current.copyWith(
      isRead: true,
      readAt: DateTime.now().toUtc(),
    );
    if (!current.isRead && _unreadCount > 0) {
      _unreadCount -= 1;
    }
    _allItems[index] = updated;
    notifyListeners();
    return Result.ok(updated);
  }

  @override
  Future<Result<void>> markAllAsRead() async {
    final now = DateTime.now().toUtc();
    _allItems = _allItems
        .map((n) => n.isRead ? n : n.copyWith(isRead: true, readAt: now))
        .toList();
    _unreadCount = 0;
    notifyListeners();
    return const Result.ok(null);
  }

  @override
  void clear() {
    _allItems = [];
    _unreadCount = 0;
    _filter = NotificationFilter.all;
    notifyListeners();
  }
}
