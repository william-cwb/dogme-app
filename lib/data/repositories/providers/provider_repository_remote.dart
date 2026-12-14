import '../../../utils/result.dart';
import '../../services/api/model/provider_models.dart';
import '../../services/api/provider_api_client.dart';
import '../../services/secure_storage_service.dart';
import 'provider_repository.dart';

/// Implementação remota do [ProviderRepository] usando Bearer token salvo.
class ProviderRepositoryRemote extends ProviderRepository {
  ProviderRepositoryRemote({
    required this._apiClient,
    required this._secureStorageService,
  });

  final ProviderApiClient _apiClient;
  final SecureStorageService _secureStorageService;

  ProviderModel? _currentProvider;

  @override
  ProviderModel? get currentProvider => _currentProvider;

  @override
  Future<Result<List<CatalogServiceOption>>> loadCatalogServices() async {
    final token = await _secureStorageService.fetchToken();
    return _apiClient.fetchActiveCatalogServices(token: token);
  }

  @override
  Future<Result<ProviderModel>> loadProvider(String providerId) async {
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    final result = await _apiClient.fetchProvider(token, providerId);
    if (result is Ok<ProviderModel>) {
      _currentProvider = result.value;
      notifyListeners();
    }
    return result;
  }

  @override
  Future<Result<ProviderModel>> createProvider(
    CreateProviderRequest request,
  ) async {
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    final result = await _apiClient.createProvider(token, request);
    switch (result) {
      case Ok<ProviderModel>(:final value):
        _currentProvider = value;
        notifyListeners();
        return Result.ok(value);
      case Error<ProviderModel>(:final error):
        return Result.error(error);
    }
  }

  @override
  Future<Result<ProviderModel>> updateProvider(
    String providerId,
    UpdateProviderRequest request,
  ) async {
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    final result = await _apiClient.updateProvider(token, providerId, request);
    if (result is Ok<ProviderModel>) {
      _currentProvider = result.value;
      notifyListeners();
    }
    return result;
  }

  @override
  Future<Result<ProviderServiceModel>> addProviderService(
    String providerId,
    CreateProviderServiceRequest request,
  ) async {
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    return _apiClient.createProviderService(token, providerId, request);
  }

  @override
  Future<Result<void>> removeProviderService(
    String providerId,
    String serviceId,
  ) async {
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    return _apiClient.deleteProviderService(token, providerId, serviceId);
  }

  @override
  Future<Result<ProviderDocumentModel>> uploadProviderDocument({
    required String providerId,
    required String documentTypeId,
    required ProviderDocumentFile file,
  }) async {
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    return _apiClient.uploadProviderDocument(
      token,
      providerId: providerId,
      documentTypeId: documentTypeId,
      file: file,
    );
  }

  @override
  Future<Result<ProviderDocumentFile>> fetchProviderDocumentFile({
    required String providerId,
    required String documentId,
  }) async {
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    return _apiClient.fetchProviderDocumentFile(
      token,
      providerId: providerId,
      documentId: documentId,
    );
  }

  @override
  void clear() {
    _currentProvider = null;
    notifyListeners();
  }
}
