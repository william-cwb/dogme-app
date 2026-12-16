import 'dart:io';

import '../../../utils/result.dart';
import 'base_api_client.dart';
import 'model/auth_models.dart';

/// Cliente HTTP de autenticação no padrão do Compass App (herdando de [BaseApiClient]).
class AuthApiClient extends BaseApiClient {
  AuthApiClient({
    super.baseUrl,
    super.clientFactory,
    super.localeProvider,
  });

  Future<Result<LoginResponse>> login(LoginRequest request) {
    return requestJson<LoginResponse>(
      method: 'POST',
      path: '/auth/login',
      body: request.toJson(),
      onSuccess: (body, _) {
        final decoded = tryDecodeMap(body);
        if (decoded == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        final loginResponse = LoginResponse.fromJson(decoded);
        if (loginResponse.token.isEmpty) {
          return const Result.error('Token de acceso no recibido.');
        }
        return Result.ok(loginResponse);
      },
    );
  }

  Future<Result<LoginResponse>> register(RegisterRequest request) {
    return requestJson<LoginResponse>(
      method: 'POST',
      path: '/auth/register',
      body: request.toJson(),
      onSuccess: (body, _) {
        final decoded = tryDecodeMap(body);
        if (decoded == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        final registerResponse = LoginResponse.fromJson(decoded);
        if (registerResponse.token.isEmpty) {
          return const Result.error('Token de acceso no recibido.');
        }
        return Result.ok(registerResponse);
      },
    );
  }

  Future<Result<MeResponse>> me(String token) {
    return requestJson<MeResponse>(
      method: 'GET',
      path: '/auth/me',
      token: token,
      onSuccess: (body, _) {
        final decoded = tryDecodeMap(body);
        if (decoded == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(MeResponse.fromJson(decoded));
      },
    );
  }

  Future<Result<void>> logout(String token) {
    return requestJson<void>(
      method: 'POST',
      path: '/auth/logout',
      token: token,
      onSuccess: (_, _) => const Result.ok(null),
      onError: (_, statusCode) => 'Error al cerrar sesión ($statusCode).',
    );
  }

  Future<Result<void>> resendVerificationEmail(String token) {
    return requestJson<void>(
      method: 'POST',
      path: '/auth/email/verification-notification',
      token: token,
      onSuccess: (_, _) => const Result.ok(null),
    );
  }

  Future<Result<String>> forgotPassword(String email) {
    return requestJson<String>(
      method: 'POST',
      path: '/auth/forgot-password',
      body: {'email': email.trim().toLowerCase()},
      onSuccess: (body, _) {
        final decoded = tryDecodeMap(body);
        final message = decoded?['message'] as String? ?? '';
        return Result.ok(message);
      },
    );
  }

  Future<Result<UserModel>> updateUserLanguage(String token, String lang) {
    return requestJson<UserModel>(
      method: 'PATCH',
      path: '/user',
      token: token,
      body: {'lang': lang},
      onSuccess: (body, _) {
        final payload = unwrapResourceMap(body);
        if (payload == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(UserModel.fromJson(payload));
      },
    );
  }

  Future<Result<UserModel>> updateProfile(
    String token,
    UpdateProfileRequest request,
  ) {
    final trimmedPhone = request.phone?.trim() ?? '';

    if (request.hasAvatarFile) {
      final fields = <String, String>{
        '_method': 'PATCH',
        'name': request.name.trim(),
        if (trimmedPhone.isNotEmpty) 'phone': trimmedPhone,
      };

      return postMultipartFile<UserModel>(
        path: '/user',
        fieldName: 'avatar',
        bytes: request.avatarBytes!,
        filename: request.avatarFilename!,
        mimeType: request.avatarMimeType ?? 'image/jpeg',
        fields: fields,
        token: token,
        onSuccess: (body, _) {
          final payload = unwrapResourceMap(body);
          if (payload == null) {
            return const Result.error('Respuesta inválida del servidor.');
          }
          return Result.ok(UserModel.fromJson(payload));
        },
      );
    }

    return requestJson<UserModel>(
      method: 'PATCH',
      path: '/user',
      token: token,
      body: {
        'name': request.name.trim(),
        'phone': trimmedPhone.isEmpty ? null : trimmedPhone,
        if (request.removeAvatar) 'remove_avatar': true,
      },
      onSuccess: (body, _) {
        final payload = unwrapResourceMap(body);
        if (payload == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(UserModel.fromJson(payload));
      },
    );
  }

  Future<Result<List<TenantModel>>> fetchAccessibleTenants(String token) {
    return requestJson<List<TenantModel>>(
      method: 'GET',
      path: '/auth/tenants',
      token: token,
      onSuccess: (body, _) {
        final decoded = tryDecodeMap(body);
        final rawList = decoded?['data'];
        if (rawList is! List) {
          return const Result.ok([]);
        }
        final tenants = rawList
            .whereType<Map<String, dynamic>>()
            .map(TenantModel.fromJson)
            .toList();
        return Result.ok(tenants);
      },
    );
  }

  Future<Result<TenantModel>> switchTenant(String token, String tenantId) {
    return requestJson<TenantModel>(
      method: 'PUT',
      path: '/auth/tenant',
      token: token,
      body: {'tenant_id': tenantId},
      onSuccess: (body, _) {
        final decoded = tryDecodeMap(body);
        final rawTenant = decoded?['tenant'];
        if (rawTenant is! Map<String, dynamic>) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(TenantModel.fromJson(rawTenant));
      },
    );
  }

  Future<Result<TenantModel>> joinTenantByCode(String token, String code) {
    return requestJson<TenantModel>(
      method: 'POST',
      path: '/auth/tenants/join',
      token: token,
      body: {'code': code.trim()},
      onSuccess: (body, _) {
        final decoded = tryDecodeMap(body);
        final rawTenant = decoded?['tenant'];
        if (rawTenant is! Map<String, dynamic>) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(TenantModel.fromJson(rawTenant));
      },
    );
  }

  @override
  String extractErrorMessage(Map<String, dynamic>? decoded, int statusCode) {
    final hasExplicitMessage =
        decoded?['errors'] is Map<String, dynamic> ||
        (decoded?['message'] is String &&
            (decoded!['message'] as String).trim().isNotEmpty);
    if (hasExplicitMessage) {
      return super.extractErrorMessage(decoded, statusCode);
    }

    if (statusCode == HttpStatus.unauthorized ||
        statusCode == HttpStatus.unprocessableEntity) {
      return 'Credenciales inválidas.';
    }
    if (statusCode == HttpStatus.tooManyRequests) {
      return 'Demasiados intentos. Intenta de nuevo en unos instantes.';
    }

    return super.extractErrorMessage(decoded, statusCode);
  }
}
