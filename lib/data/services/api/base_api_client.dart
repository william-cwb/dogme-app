import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../../config/api_config.dart';
import '../../../utils/result.dart';

/// Base compartilhada para clientes HTTP da API Dogme (`dart:io` [HttpClient]).
///
/// Centraliza headers padrão (`Accept`, `Content-Type`, `Accept-Language`,
/// `Authorization: Bearer ...`), timeouts, decodificação JSON, multipart e
/// tratamento uniforme de erros de rede e HTTP.
abstract class BaseApiClient {
  BaseApiClient({
    String? baseUrl,
    HttpClient Function()? clientFactory,
    String Function()? localeProvider,
  }) : _baseUrl = _normalizeBaseUrl(baseUrl ?? ApiConfig.baseUrl),
       _clientFactory = clientFactory ?? HttpClient.new,
       _localeProvider = localeProvider ?? (() => ApiConfig.defaultLocale);

  final String _baseUrl;
  final HttpClient Function() _clientFactory;
  final String Function() _localeProvider;

  @protected
  String get baseUrl => _baseUrl;

  @protected
  String get currentLocale => _localeProvider();

  static String _normalizeBaseUrl(String url) {
    return url.endsWith('/') ? url.substring(0, url.length - 1) : url;
  }

  @protected
  Uri buildUri(String path, {Map<String, String>? queryParameters}) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$_baseUrl$normalizedPath');
    if (queryParameters == null || queryParameters.isEmpty) {
      return uri;
    }
    return uri.replace(queryParameters: queryParameters);
  }

  @protected
  Future<Result<T>> requestJson<T>({
    required String method,
    required String path,
    required Result<T> Function(String body, int statusCode) onSuccess,
    Map<String, String>? queryParameters,
    Object? body,
    String? token,
    String Function(Map<String, dynamic>? decoded, int statusCode)? onError,
  }) async {
    final client = _clientFactory();
    try {
      final uri = buildUri(path, queryParameters: queryParameters);
      final request = await client
          .openUrl(method, uri)
          .timeout(ApiConfig.timeout);
      _applyDefaultHeaders(request, token: token);

      if (body != null) {
        request.add(utf8.encode(jsonEncode(body)));
      }

      final response = await request.close().timeout(ApiConfig.timeout);
      final responseBody = await response.transform(utf8.decoder).join();

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return onSuccess(responseBody, response.statusCode);
      }

      final decoded = tryDecodeMap(responseBody);
      final message = onError != null
          ? onError(decoded, response.statusCode)
          : extractErrorMessage(decoded, response.statusCode);
      return Result.error(message);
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

  @protected
  Future<Result<T>> postMultipartFile<T>({
    required String path,
    required String fieldName,
    required Uint8List bytes,
    required String filename,
    required String mimeType,
    required Result<T> Function(String body, int statusCode) onSuccess,
    Map<String, String>? fields,
    String? token,
  }) async {
    final client = _clientFactory();
    try {
      final uri = buildUri(path);
      final boundary =
          '----DogmeMultipartBoundary${DateTime.now().microsecondsSinceEpoch}';
      final safeFilename = filename.replaceAll('"', '');

      final fieldsBuffer = StringBuffer();
      if (fields != null) {
        for (final entry in fields.entries) {
          fieldsBuffer.write(
            '--$boundary\r\n'
            'Content-Disposition: form-data; name="${entry.key}"\r\n\r\n'
            '${entry.value}\r\n',
          );
        }
      }

      final fieldsPart = utf8.encode(fieldsBuffer.toString());
      final headerPart = utf8.encode(
        '--$boundary\r\n'
        'Content-Disposition: form-data; name="$fieldName"; filename="$safeFilename"\r\n'
        'Content-Type: $mimeType\r\n\r\n',
      );
      final footerPart = utf8.encode('\r\n--$boundary--\r\n');

      final request = await client.postUrl(uri).timeout(ApiConfig.timeout);
      _applyDefaultHeaders(
        request,
        token: token,
        contentType: 'multipart/form-data; boundary=$boundary',
      );
      request.contentLength =
          fieldsPart.length +
          headerPart.length +
          bytes.length +
          footerPart.length;

      if (fieldsPart.isNotEmpty) {
        request.add(fieldsPart);
      }
      request.add(headerPart);
      request.add(bytes);
      request.add(footerPart);

      final response = await request.close().timeout(ApiConfig.timeout);
      final responseBody = await response.transform(utf8.decoder).join();

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return onSuccess(responseBody, response.statusCode);
      }

      return Result.error(
        extractErrorMessage(tryDecodeMap(responseBody), response.statusCode),
      );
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

  @protected
  Future<Result<({Uint8List bytes, String mimeType})>> requestBytes({
    required String path,
    String? token,
  }) async {
    final client = _clientFactory();
    try {
      final uri = buildUri(path);
      final request = await client.getUrl(uri).timeout(ApiConfig.timeout);
      request.headers.set(HttpHeaders.acceptHeader, '*/*');
      request.headers.set(HttpHeaders.acceptLanguageHeader, _localeProvider());
      if (token != null && token.isNotEmpty) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      }

      final response = await request.close().timeout(ApiConfig.timeout);
      final bytes = await consolidateHttpClientResponseBytes(response);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final mimeType =
            response.headers.contentType?.mimeType ?? 'application/octet-stream';
        return Result.ok((bytes: bytes, mimeType: mimeType));
      }

      final bodyText = utf8.decode(bytes, allowMalformed: true);
      return Result.error(
        extractErrorMessage(tryDecodeMap(bodyText), response.statusCode),
      );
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

  void _applyDefaultHeaders(
    HttpClientRequest request, {
    String? token,
    String contentType = 'application/json; charset=utf-8',
  }) {
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    request.headers.set(HttpHeaders.contentTypeHeader, contentType);
    request.headers.set(HttpHeaders.acceptLanguageHeader, _localeProvider());
    if (token != null && token.isNotEmpty) {
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    }
  }

  @protected
  Map<String, dynamic>? tryDecodeMap(String body) {
    if (body.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(body);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  @protected
  List<dynamic>? tryDecodeList(String body) {
    if (body.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(body);
      if (decoded is List<dynamic>) {
        return decoded;
      }
      if (decoded is Map<String, dynamic> && decoded['data'] is List<dynamic>) {
        return decoded['data'] as List<dynamic>;
      }
      return null;
    } on FormatException {
      return null;
    }
  }

  /// Faz unwrap de `{ "data": { ... } }` apenas quando não há `id` na raiz
  /// (protege resources como `NotificationResource` que possuem campo `data`).
  @protected
  Map<String, dynamic>? unwrapResourceMap(String body) {
    final decoded = tryDecodeMap(body);
    if (decoded == null) return null;
    if (!decoded.containsKey('id') && decoded['data'] is Map<String, dynamic>) {
      return decoded['data'] as Map<String, dynamic>;
    }
    return decoded;
  }

  @protected
  String extractErrorMessage(Map<String, dynamic>? decoded, int statusCode) {
    final errors = decoded?['errors'];
    if (errors is Map<String, dynamic>) {
      for (final value in errors.values) {
        if (value is List && value.isNotEmpty) {
          final first = value.first;
          if (first is String && first.trim().isNotEmpty) {
            return first.trim();
          }
        }
      }
    }

    final message = decoded?['message'];
    if (message is String && message.trim().isNotEmpty) {
      return message;
    }

    return 'Error inesperado ($statusCode).';
  }
}
