import '../../../utils/result.dart';
import 'base_api_client.dart';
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
}
