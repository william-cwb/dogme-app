import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../../../config/api_config.dart';
import '../../../utils/result.dart';
import 'model/notification_models.dart';

/// Cliente HTTP de notificações conectado aos endpoints `/api/notifications`.
class NotificationApiClient {
  NotificationApiClient({
    String? baseUrl,
    HttpClient Function()? clientFactory,
    String Function()? localeProvider,
  }) : _baseUrl = _normalizeBaseUrl(baseUrl ?? ApiConfig.baseUrl),
       _clientFactory = clientFactory ?? HttpClient.new,
       _localeProvider = localeProvider ?? (() => ApiConfig.defaultLocale);

  final String _baseUrl;
  final HttpClient Function() _clientFactory;
  final String Function() _localeProvider;

  static String _normalizeBaseUrl(String url) {
    return url.endsWith('/') ? url.substring(0, url.length - 1) : url;
  }

  Future<Result<NotificationsPageResponse>> fetchNotifications(
    String token, {
    NotificationFilter status = NotificationFilter.all,
    int page = 1,
    int perPage = 15,
  }) async {
    final client = _clientFactory();
    try {
      final uri = Uri.parse('$_baseUrl/notifications').replace(
        queryParameters: {
          'status': status.apiValue,
          'page': '$page',
          'per_page': '$perPage',
        },
      );
      final httpRequest = await client.getUrl(uri).timeout(ApiConfig.timeout);
      _applyDefaultHeaders(httpRequest, token: token);

      final response = await httpRequest.close().timeout(ApiConfig.timeout);
      final body = await response.transform(utf8.decoder).join();
      final decoded = _tryDecodeMap(body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (decoded == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(NotificationsPageResponse.fromJson(decoded));
      }

      return Result.error(_extractErrorMessage(decoded, response.statusCode));
    } on SocketException {
      return const Result.error(
        'No fue posible conectar con el servidor. Verifica tu conexión.',
      );
    } on TimeoutException {
      return const Result.error(
        'Tiempo de espera agotado al conectar con el servidor.',
      );
    } on Exception catch (e) {
      return Result.error(e.toString());
    } finally {
      client.close(force: true);
    }
  }

  Future<Result<int>> fetchUnreadCount(String token) async {
    final client = _clientFactory();
    try {
      final uri = Uri.parse('$_baseUrl/notifications/unread-count');
      final httpRequest = await client.getUrl(uri).timeout(ApiConfig.timeout);
      _applyDefaultHeaders(httpRequest, token: token);

      final response = await httpRequest.close().timeout(ApiConfig.timeout);
      final body = await response.transform(utf8.decoder).join();
      final decoded = _tryDecodeMap(body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final count = (decoded?['unread_count'] as num?)?.toInt() ?? 0;
        return Result.ok(count);
      }

      return Result.error(_extractErrorMessage(decoded, response.statusCode));
    } on Exception catch (e) {
      return Result.error(e.toString());
    } finally {
      client.close(force: true);
    }
  }

  Future<Result<AppNotification>> markAsRead(
    String token,
    String notificationId,
  ) async {
    final client = _clientFactory();
    try {
      final uri = Uri.parse('$_baseUrl/notifications/$notificationId/read');
      final httpRequest = await client.patchUrl(uri).timeout(ApiConfig.timeout);
      _applyDefaultHeaders(httpRequest, token: token);

      final response = await httpRequest.close().timeout(ApiConfig.timeout);
      final body = await response.transform(utf8.decoder).join();
      final decoded = _tryDecodeMap(body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (decoded == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        // Defensivo: NotificationResource tem seu próprio campo `data` (payload),
        // então só fazemos unwrap se não houver `id` na raiz.
        final payload =
            !decoded.containsKey('id') && decoded['data'] is Map<String, dynamic>
            ? decoded['data'] as Map<String, dynamic>
            : decoded;
        return Result.ok(AppNotification.fromJson(payload));
      }

      return Result.error(_extractErrorMessage(decoded, response.statusCode));
    } on Exception catch (e) {
      return Result.error(e.toString());
    } finally {
      client.close(force: true);
    }
  }

  Future<Result<int>> markAllAsRead(String token) async {
    final client = _clientFactory();
    try {
      final uri = Uri.parse('$_baseUrl/notifications/read-all');
      final httpRequest = await client.patchUrl(uri).timeout(ApiConfig.timeout);
      _applyDefaultHeaders(httpRequest, token: token);

      final response = await httpRequest.close().timeout(ApiConfig.timeout);
      final body = await response.transform(utf8.decoder).join();
      final decoded = _tryDecodeMap(body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final markedCount = (decoded?['marked_count'] as num?)?.toInt() ?? 0;
        return Result.ok(markedCount);
      }

      return Result.error(_extractErrorMessage(decoded, response.statusCode));
    } on Exception catch (e) {
      return Result.error(e.toString());
    } finally {
      client.close(force: true);
    }
  }

  void _applyDefaultHeaders(HttpClientRequest request, {required String token}) {
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    request.headers.set(
      HttpHeaders.contentTypeHeader,
      'application/json; charset=utf-8',
    );
    request.headers.set(HttpHeaders.acceptLanguageHeader, _localeProvider());
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
  }

  Map<String, dynamic>? _tryDecodeMap(String body) {
    if (body.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(body);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  String _extractErrorMessage(Map<String, dynamic>? decoded, int statusCode) {
    final message = decoded?['message'];
    if (message is String && message.trim().isNotEmpty) {
      return message;
    }
    return 'Error inesperado ($statusCode).';
  }
}
