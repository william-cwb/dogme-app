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

  Future<Result<void>> createProviderService(
    String token,
    String providerId,
    CreateProviderServiceRequest payload,
  ) {
    return requestJson<void>(
      method: 'POST',
      path: '/providers/$providerId/services',
      token: token,
      body: payload.toJson(),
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
}
