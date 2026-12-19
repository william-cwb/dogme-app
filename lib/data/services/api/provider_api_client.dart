import '../../../utils/result.dart';
import 'base_api_client.dart';
import 'model/banner_models.dart';
import 'model/provider_models.dart';

/// Cliente HTTP de fornecedores conectado aos endpoints `/api/providers` e `/api/catalog-services`.
class ProviderApiClient extends BaseApiClient {
  ProviderApiClient({
    super.baseUrl,
    super.clientFactory,
    super.localeProvider,
  });

  Future<Result<List<CatalogServiceOption>>> fetchActiveCatalogServices({
    String? token,
  }) {
    return requestJson<List<CatalogServiceOption>>(
      method: 'GET',
      path: '/catalog-services',
      token: token,
      queryParameters: {
        'status': 'active',
        'with_document_types': '1',
        'locale': currentLocale,
      },
      onSuccess: (body, _) {
        final list = tryDecodeList(body);
        if (list == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(
          list
              .whereType<Map<String, dynamic>>()
              .map(CatalogServiceOption.fromJson)
              .toList(),
        );
      },
    );
  }

  Future<Result<List<BannerModel>>> fetchActiveBanners({
    String? tenantId,
    String placement = 'explore_top',
    String? token,
  }) {
    final trimmedTenant = tenantId?.trim() ?? '';
    return requestJson<List<BannerModel>>(
      method: 'GET',
      path: '/banners',
      token: token,
      queryParameters: {
        if (trimmedTenant.isNotEmpty) 'tenant_id': trimmedTenant,
        'placement': placement,
        'locale': currentLocale,
      },
      onSuccess: (body, _) {
        final list = tryDecodeList(body);
        if (list == null) {
          return const Result.ok([]);
        }
        return Result.ok(
          list
              .whereType<Map<String, dynamic>>()
              .map(BannerModel.fromJson)
              .toList(),
        );
      },
    );
  }

  Future<Result<ProviderSearchPage>> searchProviders({
    required ProviderSearchQuery query,
    String? token,
  }) {
    return requestJson<ProviderSearchPage>(
      method: 'GET',
      path: '/providers',
      token: token,
      queryParameters: {
        ...query.toQueryParameters(),
        'locale': currentLocale,
      },
      onSuccess: (body, _) {
        final decoded = tryDecodeMap(body);
        if (decoded == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }

        final rawItems = decoded['data'];
        final items = rawItems is List
            ? rawItems
                  .whereType<Map<String, dynamic>>()
                  .map(ProviderModel.fromJson)
                  .toList()
            : const <ProviderModel>[];

        final meta = decoded['meta'] is Map<String, dynamic>
            ? decoded['meta'] as Map<String, dynamic>
            : decoded;

        int parseInt(dynamic raw, int fallback) {
          if (raw is int) return raw;
          if (raw is num) return raw.toInt();
          if (raw is String) return int.tryParse(raw) ?? fallback;
          return fallback;
        }

        return Result.ok(
          ProviderSearchPage(
            items: items,
            currentPage: parseInt(meta['current_page'], query.page),
            lastPage: parseInt(meta['last_page'], 1),
            total: parseInt(meta['total'], items.length),
          ),
        );
      },
    );
  }

  Future<Result<ProviderModel>> fetchProvider(
    String token,
    String providerId,
  ) {
    return requestJson<ProviderModel>(
      method: 'GET',
      path: '/providers/$providerId',
      token: token,
      onSuccess: (body, _) {
        final data = unwrapResourceMap(body);
        if (data == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(ProviderModel.fromJson(data));
      },
    );
  }

  Future<Result<bool>> favoriteProvider(String token, String providerId) {
    return requestJson<bool>(
      method: 'POST',
      path: '/providers/$providerId/favorite',
      token: token,
      onSuccess: (_, _) => const Result.ok(true),
    );
  }

  Future<Result<bool>> unfavoriteProvider(String token, String providerId) {
    return requestJson<bool>(
      method: 'DELETE',
      path: '/providers/$providerId/favorite',
      token: token,
      onSuccess: (_, _) => const Result.ok(false),
    );
  }

  Future<Result<ProviderModel>> createProvider(
    String token,
    CreateProviderRequest payload,
  ) {
    return requestJson<ProviderModel>(
      method: 'POST',
      path: '/providers',
      token: token,
      body: payload.toJson(),
      onSuccess: (body, _) {
        final data = unwrapResourceMap(body);
        if (data == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(ProviderModel.fromJson(data));
      },
    );
  }

  Future<Result<ProviderModel>> updateProvider(
    String token,
    String providerId,
    UpdateProviderRequest payload,
  ) {
    return requestJson<ProviderModel>(
      method: 'PUT',
      path: '/providers/$providerId',
      token: token,
      body: payload.toJson(),
      onSuccess: (body, _) {
        final data = unwrapResourceMap(body);
        if (data == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(ProviderModel.fromJson(data));
      },
    );
  }

  Future<Result<ProviderServiceModel>> createProviderService(
    String token,
    String providerId,
    CreateProviderServiceRequest payload,
  ) {
    return requestJson<ProviderServiceModel>(
      method: 'POST',
      path: '/providers/$providerId/services',
      token: token,
      body: payload.toJson(),
      onSuccess: (body, _) {
        final data = unwrapResourceMap(body);
        if (data == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(ProviderServiceModel.fromJson(data));
      },
    );
  }

  Future<Result<void>> deleteProviderService(
    String token,
    String providerId,
    String serviceId,
  ) {
    return requestJson<void>(
      method: 'DELETE',
      path: '/providers/$providerId/services/$serviceId',
      token: token,
      onSuccess: (_, _) => const Result.ok(null),
    );
  }

  Future<Result<ProviderDocumentModel>> uploadProviderDocument(
    String token, {
    required String providerId,
    required String documentTypeId,
    required ProviderDocumentFile file,
  }) {
    return postMultipartFile<ProviderDocumentModel>(
      path: '/providers/$providerId/documents',
      fieldName: 'file',
      bytes: file.bytes,
      filename: file.filename,
      mimeType: file.mimeType,
      fields: {'document_type_id': documentTypeId},
      token: token,
      onSuccess: (body, _) {
        final data = unwrapResourceMap(body);
        if (data == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(ProviderDocumentModel.fromJson(data));
      },
    );
  }

  Future<Result<ProviderDocumentFile>> fetchProviderDocumentFile(
    String token, {
    required String providerId,
    required String documentId,
  }) async {
    final result = await requestBytes(
      path: '/providers/$providerId/documents/$documentId/file',
      token: token,
    );
    switch (result) {
      case Ok(:final value):
        final ext = value.mimeType.contains('pdf')
            ? 'pdf'
            : value.mimeType.contains('png')
            ? 'png'
            : 'jpg';
        return Result.ok(
          ProviderDocumentFile(
            bytes: value.bytes,
            filename: 'document.$ext',
            mimeType: value.mimeType,
          ),
        );
      case Error(:final error):
        return Result.error(error);
    }
  }

  Future<Result<List<ProviderLocationModel>>> fetchProviderLocations(
    String token,
    String providerId,
  ) {
    return requestJson<List<ProviderLocationModel>>(
      method: 'GET',
      path: '/providers/$providerId/locations',
      token: token,
      queryParameters: const {'paginate': 'false'},
      onSuccess: (body, _) {
        final list = tryDecodeList(body);
        if (list == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(
          list
              .whereType<Map<String, dynamic>>()
              .map(ProviderLocationModel.fromJson)
              .toList(),
        );
      },
    );
  }

  Future<Result<ProviderLocationModel>> createProviderLocation(
    String token,
    String providerId,
    SaveProviderLocationRequest payload,
  ) {
    return requestJson<ProviderLocationModel>(
      method: 'POST',
      path: '/providers/$providerId/locations',
      token: token,
      body: payload.toJson(),
      onSuccess: (body, _) {
        final data = unwrapResourceMap(body);
        if (data == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(ProviderLocationModel.fromJson(data));
      },
    );
  }

  Future<Result<ProviderLocationModel>> updateProviderLocation(
    String token,
    String providerId,
    String locationId,
    SaveProviderLocationRequest payload,
  ) {
    return requestJson<ProviderLocationModel>(
      method: 'PATCH',
      path: '/providers/$providerId/locations/$locationId',
      token: token,
      body: payload.toJson(),
      onSuccess: (body, _) {
        final data = unwrapResourceMap(body);
        if (data == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(ProviderLocationModel.fromJson(data));
      },
    );
  }

  Future<Result<void>> deleteProviderLocation(
    String token,
    String providerId,
    String locationId,
  ) {
    return requestJson<void>(
      method: 'DELETE',
      path: '/providers/$providerId/locations/$locationId',
      token: token,
      onSuccess: (_, _) => const Result.ok(null),
    );
  }

  Future<Result<List<ProviderMemberModel>>> fetchProviderMembers(
    String token,
    String providerId,
  ) {
    return requestJson<List<ProviderMemberModel>>(
      method: 'GET',
      path: '/providers/$providerId/members',
      token: token,
      onSuccess: (body, _) {
        final list = tryDecodeList(body);
        if (list == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(
          list
              .whereType<Map<String, dynamic>>()
              .map(ProviderMemberModel.fromJson)
              .toList(),
        );
      },
    );
  }

  Future<Result<ProviderMemberModel>> updateProviderMember(
    String token,
    String providerId,
    String memberId,
    UpdateProviderMemberRequest payload,
  ) {
    return requestJson<ProviderMemberModel>(
      method: 'PATCH',
      path: '/providers/$providerId/members/$memberId',
      token: token,
      body: payload.toJson(),
      onSuccess: (body, _) {
        final data = unwrapResourceMap(body);
        if (data == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(ProviderMemberModel.fromJson(data));
      },
    );
  }

  Future<Result<ProviderMemberInvitationModel>> inviteProviderMember(
    String token,
    String providerId,
    InviteProviderMemberRequest payload,
  ) {
    return requestJson<ProviderMemberInvitationModel>(
      method: 'POST',
      path: '/providers/$providerId/invitations',
      token: token,
      body: payload.toJson(),
      onSuccess: (body, _) {
        final decoded = tryDecodeMap(body);
        final rawInvitation = decoded?['invitation'];
        if (rawInvitation is Map<String, dynamic>) {
          return Result.ok(
            ProviderMemberInvitationModel.fromJson(rawInvitation),
          );
        }
        if (decoded != null && decoded.containsKey('email')) {
          return Result.ok(ProviderMemberInvitationModel.fromJson(decoded));
        }
        return const Result.error('Respuesta inválida del servidor.');
      },
    );
  }

  Future<Result<List<ProviderMemberInvitationModel>>>
  fetchProviderMemberInvitations(
    String token,
    String providerId,
  ) {
    return requestJson<List<ProviderMemberInvitationModel>>(
      method: 'GET',
      path: '/invitations',
      token: token,
      queryParameters: {
        'type': 'provider_member',
        'status': 'pending',
        'provider_id': providerId,
        'paginate': 'false',
      },
      onSuccess: (body, _) {
        final list = tryDecodeList(body);
        if (list == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(
          list
              .whereType<Map<String, dynamic>>()
              .map(ProviderMemberInvitationModel.fromJson)
              .toList(),
        );
      },
    );
  }

  Future<Result<void>> revokeProviderMemberInvitation(
    String token,
    String invitationToken,
  ) {
    return requestJson<void>(
      method: 'DELETE',
      path: '/invitations/$invitationToken',
      token: token,
      onSuccess: (_, _) => const Result.ok(null),
    );
  }
}
