import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../../../config/api_config.dart';
import '../../../utils/result.dart';
import 'model/auth_models.dart';

/// Cliente HTTP de autenticação no padrão do Compass App (usando `dart:io` [HttpClient]).
class AuthApiClient {
  AuthApiClient({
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

  Future<Result<LoginResponse>> login(LoginRequest request) async {
    final client = _clientFactory();
    try {
      final uri = Uri.parse('$_baseUrl/auth/login');
      final httpRequest = await client.postUrl(uri).timeout(ApiConfig.timeout);
      _applyDefaultHeaders(httpRequest);
      httpRequest.write(jsonEncode(request.toJson()));

      final response = await httpRequest.close().timeout(ApiConfig.timeout);
      final body = await response.transform(utf8.decoder).join();
      final decoded = _tryDecodeMap(body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (decoded == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        final loginResponse = LoginResponse.fromJson(decoded);
        if (loginResponse.token.isEmpty) {
          return const Result.error('Token de acceso no recibido.');
        }
        return Result.ok(loginResponse);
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

  Future<Result<MeResponse>> me(String token) async {
    final client = _clientFactory();
    try {
      final uri = Uri.parse('$_baseUrl/auth/me');
      final httpRequest = await client.getUrl(uri).timeout(ApiConfig.timeout);
      _applyDefaultHeaders(httpRequest, token: token);

      final response = await httpRequest.close().timeout(ApiConfig.timeout);
      final body = await response.transform(utf8.decoder).join();
      final decoded = _tryDecodeMap(body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (decoded == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(MeResponse.fromJson(decoded));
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

  Future<Result<void>> logout(String token) async {
    final client = _clientFactory();
    try {
      final uri = Uri.parse('$_baseUrl/auth/logout');
      final httpRequest = await client.postUrl(uri).timeout(ApiConfig.timeout);
      _applyDefaultHeaders(httpRequest, token: token);

      final response = await httpRequest.close().timeout(ApiConfig.timeout);
      await response.drain<void>();

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return const Result.ok(null);
      }

      return Result.error('Error al cerrar sesión (${response.statusCode}).');
    } on Exception catch (e) {
      return Result.error(e.toString());
    } finally {
      client.close(force: true);
    }
  }

  Future<Result<UserModel>> updateUserLanguage(
    String token,
    String lang,
  ) async {
    final client = _clientFactory();
    try {
      final uri = Uri.parse('$_baseUrl/user');
      final httpRequest = await client.patchUrl(uri).timeout(ApiConfig.timeout);
      _applyDefaultHeaders(httpRequest, token: token);
      httpRequest.write(jsonEncode({'lang': lang}));

      final response = await httpRequest.close().timeout(ApiConfig.timeout);
      final body = await response.transform(utf8.decoder).join();
      final decoded = _tryDecodeMap(body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (decoded == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        final userPayload = decoded['data'] is Map<String, dynamic>
            ? decoded['data'] as Map<String, dynamic>
            : decoded;
        return Result.ok(UserModel.fromJson(userPayload));
      }

      return Result.error(_extractErrorMessage(decoded, response.statusCode));
    } on Exception catch (e) {
      return Result.error(e.toString());
    } finally {
      client.close(force: true);
    }
  }

  Future<Result<List<TenantModel>>> fetchAccessibleTenants(String token) async {
    final client = _clientFactory();
    try {
      final uri = Uri.parse('$_baseUrl/auth/tenants');
      final httpRequest = await client.getUrl(uri).timeout(ApiConfig.timeout);
      _applyDefaultHeaders(httpRequest, token: token);

      final response = await httpRequest.close().timeout(ApiConfig.timeout);
      final body = await response.transform(utf8.decoder).join();
      final decoded = _tryDecodeMap(body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final rawList = decoded?['data'];
        if (rawList is! List) {
          return const Result.ok([]);
        }
        final tenants = rawList
            .whereType<Map<String, dynamic>>()
            .map(TenantModel.fromJson)
            .toList();
        return Result.ok(tenants);
      }

      return Result.error(_extractErrorMessage(decoded, response.statusCode));
    } on Exception catch (e) {
      return Result.error(e.toString());
    } finally {
      client.close(force: true);
    }
  }

  Future<Result<TenantModel>> switchTenant(
    String token,
    String tenantId,
  ) async {
    final client = _clientFactory();
    try {
      final uri = Uri.parse('$_baseUrl/auth/tenant');
      final httpRequest = await client.putUrl(uri).timeout(ApiConfig.timeout);
      _applyDefaultHeaders(httpRequest, token: token);
      httpRequest.write(jsonEncode({'tenant_id': tenantId}));

      final response = await httpRequest.close().timeout(ApiConfig.timeout);
      final body = await response.transform(utf8.decoder).join();
      final decoded = _tryDecodeMap(body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final rawTenant = decoded?['tenant'];
        if (rawTenant is! Map<String, dynamic>) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(TenantModel.fromJson(rawTenant));
      }

      return Result.error(_extractErrorMessage(decoded, response.statusCode));
    } on Exception catch (e) {
      return Result.error(e.toString());
    } finally {
      client.close(force: true);
    }
  }

  Future<Result<TenantModel>> joinTenantByCode(
    String token,
    String code,
  ) async {
    final client = _clientFactory();
    try {
      final uri = Uri.parse('$_baseUrl/auth/tenants/join');
      final httpRequest = await client.postUrl(uri).timeout(ApiConfig.timeout);
      _applyDefaultHeaders(httpRequest, token: token);
      httpRequest.write(jsonEncode({'code': code.trim()}));

      final response = await httpRequest.close().timeout(ApiConfig.timeout);
      final body = await response.transform(utf8.decoder).join();
      final decoded = _tryDecodeMap(body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final rawTenant = decoded?['tenant'];
        if (rawTenant is! Map<String, dynamic>) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(TenantModel.fromJson(rawTenant));
      }

      return Result.error(_extractErrorMessage(decoded, response.statusCode));
    } on Exception catch (e) {
      return Result.error(e.toString());
    } finally {
      client.close(force: true);
    }
  }

  void _applyDefaultHeaders(HttpClientRequest request, {String? token}) {
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    request.headers.set(
      HttpHeaders.contentTypeHeader,
      'application/json; charset=utf-8',
    );
    request.headers.set(
      HttpHeaders.acceptLanguageHeader,
      _localeProvider(),
    );
    if (token != null && token.isNotEmpty) {
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    }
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
    if (decoded != null) {
      final errors = decoded['errors'];
      if (errors is Map<String, dynamic>) {
        for (final entry in errors.values) {
          if (entry is List && entry.isNotEmpty && entry.first is String) {
            return entry.first as String;
          }
        }
      }

      final message = decoded['message'];
      if (message is String && message.trim().isNotEmpty) {
        return message;
      }
    }

    if (statusCode == HttpStatus.unauthorized ||
        statusCode == HttpStatus.unprocessableEntity) {
      return 'Credenciales inválidas.';
    }
    if (statusCode == HttpStatus.tooManyRequests) {
      return 'Demasiados intentos. Intenta de nuevo en unos instantes.';
    }

    return 'Error inesperado ($statusCode).';
  }
}
