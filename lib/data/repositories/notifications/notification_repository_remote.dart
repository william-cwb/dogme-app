import '../../../utils/result.dart';
import '../../services/api/model/notification_models.dart';
import '../../services/api/notification_api_client.dart';
import '../../services/secure_storage_service.dart';
import 'notification_repository.dart';

/// Implementação remota do [NotificationRepository] usando Bearer token salvo.
class NotificationRepositoryRemote extends NotificationRepository {
  NotificationRepositoryRemote({
    required this._apiClient,
    required this._secureStorageService,
  });

  final NotificationApiClient _apiClient;
  final SecureStorageService _secureStorageService;

  List<AppNotification> _items = const [];
  int _unreadCount = 0;
  NotificationFilter _filter = NotificationFilter.all;
  int _currentPage = 1;
  int _lastPage = 1;

  @override
  List<AppNotification> get items => List.unmodifiable(_items);

  @override
  int get unreadCount => _unreadCount;

  @override
  NotificationFilter get filter => _filter;

  @override
  bool get hasMore => _currentPage < _lastPage;

  @override
  Future<Result<void>> loadNotifications({
    NotificationFilter? filter,
  }) async {
    final targetFilter = filter ?? _filter;
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    final result = await _apiClient.fetchNotifications(
      token,
      status: targetFilter,
      page: 1,
    );

    switch (result) {
      case Ok<NotificationsPageResponse>():
        _filter = targetFilter;
        _items = result.value.items;
        _unreadCount = result.value.unreadCount;
        _currentPage = result.value.currentPage;
        _lastPage = result.value.lastPage;
        notifyListeners();
        return const Result.ok(null);
      case Error<NotificationsPageResponse>():
        return Result.error(result.error);
    }
  }

  @override
  Future<Result<void>> loadMore() async {
    if (!hasMore) return const Result.ok(null);

    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    final nextPage = _currentPage + 1;
    final result = await _apiClient.fetchNotifications(
      token,
      status: _filter,
      page: nextPage,
    );

    switch (result) {
      case Ok<NotificationsPageResponse>():
        final existingIds = _items.map((n) => n.id).toSet();
        final appended = result.value.items
            .where((n) => !existingIds.contains(n.id))
            .toList();
        _items = [..._items, ...appended];
        _unreadCount = result.value.unreadCount;
        _currentPage = result.value.currentPage;
        _lastPage = result.value.lastPage;
        notifyListeners();
        return const Result.ok(null);
      case Error<NotificationsPageResponse>():
        return Result.error(result.error);
    }
  }

  @override
  Future<Result<int>> refreshUnreadCount() async {
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.ok(0);
    }

    final result = await _apiClient.fetchUnreadCount(token);
    switch (result) {
      case Ok<int>():
        if (_unreadCount != result.value) {
          _unreadCount = result.value;
          notifyListeners();
        }
        return Result.ok(_unreadCount);
      case Error<int>():
        return Result.error(result.error);
    }
  }

  @override
  Future<Result<AppNotification>> markAsRead(String notificationId) async {
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    final previous = _items
        .where((item) => item.id == notificationId)
        .firstOrNull;
    final result = await _apiClient.markAsRead(token, notificationId);

    switch (result) {
      case Ok<AppNotification>():
        final updated = result.value;
        if (previous != null && !previous.isRead && _unreadCount > 0) {
          _unreadCount -= 1;
        }

        if (_filter == NotificationFilter.unread) {
          _items = _items.where((item) => item.id != notificationId).toList();
        } else {
          _items = _items
              .map((item) => item.id == notificationId ? updated : item)
              .toList();
        }
        notifyListeners();
        return Result.ok(updated);
      case Error<AppNotification>():
        return Result.error(result.error);
    }
  }

  @override
  Future<Result<void>> markAllAsRead() async {
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    final result = await _apiClient.markAllAsRead(token);
    switch (result) {
      case Ok<int>():
        _unreadCount = 0;
        final now = DateTime.now().toUtc();
        if (_filter == NotificationFilter.unread) {
          _items = const [];
        } else {
          _items = _items
              .map(
                (item) => item.isRead
                    ? item
                    : item.copyWith(isRead: true, readAt: now),
              )
              .toList();
        }
        notifyListeners();
        return const Result.ok(null);
      case Error<int>():
        return Result.error(result.error);
    }
  }

  @override
  void clear() {
    _items = const [];
    _unreadCount = 0;
    _filter = NotificationFilter.all;
    _currentPage = 1;
    _lastPage = 1;
    notifyListeners();
  }
}
