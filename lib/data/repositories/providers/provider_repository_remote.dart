import '../../../utils/result.dart';
import '../../services/api/model/banner_models.dart';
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
  final Map<String, bool> _favoriteOverrides = {};

  @override
  ProviderModel? get currentProvider => _currentProvider;

  @override
  bool? favoriteOverrideFor(String providerId) =>
      _favoriteOverrides[providerId];

  @override
  Future<Result<List<CatalogServiceOption>>> loadCatalogServices() async {
    final token = await _secureStorageService.fetchToken();
    return _apiClient.fetchActiveCatalogServices(token: token);
  }

  @override
  Future<Result<List<BannerModel>>> loadBanners({
    String? tenantId,
    String placement = 'explore_top',
  }) async {
    final token = await _secureStorageService.fetchToken();
    return _apiClient.fetchActiveBanners(
      tenantId: tenantId,
      placement: placement,
      token: token,
    );
  }

  @override
  Future<Result<ProviderSearchPage>> searchProviders(
    ProviderSearchQuery query,
  ) async {
    final token = await _secureStorageService.fetchToken();
    return _apiClient.searchProviders(query: query, token: token);
  }

  @override
  Future<Result<ProviderModel>> fetchPublicProvider(String providerId) async {
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }
    return _apiClient.fetchProvider(token, providerId);
  }

  @override
  Future<Result<bool>> setProviderFavorite(
    String providerId, {
    required bool isFavorited,
  }) async {
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    final result = isFavorited
        ? await _apiClient.favoriteProvider(token, providerId)
        : await _apiClient.unfavoriteProvider(token, providerId);

    if (result case Ok<bool>(:final value)) {
      _favoriteOverrides[providerId] = value;
      notifyListeners();
    }

    return result;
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
  Future<Result<List<ProviderLocationModel>>> loadProviderLocations(
    String providerId,
  ) async {
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    return _apiClient.fetchProviderLocations(token, providerId);
  }

  @override
  Future<Result<ProviderLocationModel>> createProviderLocation(
    String providerId,
    SaveProviderLocationRequest request,
  ) async {
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    return _apiClient.createProviderLocation(token, providerId, request);
  }

  @override
  Future<Result<ProviderLocationModel>> updateProviderLocation(
    String providerId,
    String locationId,
    SaveProviderLocationRequest request,
  ) async {
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    return _apiClient.updateProviderLocation(
      token,
      providerId,
      locationId,
      request,
    );
  }

  @override
  Future<Result<void>> deleteProviderLocation(
    String providerId,
    String locationId,
  ) async {
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    return _apiClient.deleteProviderLocation(token, providerId, locationId);
  }

  @override
  Future<Result<List<ProviderMemberModel>>> loadProviderMembers(
    String providerId,
  ) async {
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    return _apiClient.fetchProviderMembers(token, providerId);
  }

  @override
  Future<Result<ProviderMemberModel>> updateProviderMember(
    String providerId,
    String memberId,
    UpdateProviderMemberRequest request,
  ) async {
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    return _apiClient.updateProviderMember(
      token,
      providerId,
      memberId,
      request,
    );
  }

  @override
  Future<Result<ProviderMemberInvitationModel>> inviteProviderMember(
    String providerId,
    InviteProviderMemberRequest request,
  ) async {
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    return _apiClient.inviteProviderMember(token, providerId, request);
  }

  @override
  Future<Result<List<ProviderMemberInvitationModel>>>
  loadProviderMemberInvitations(
    String providerId,
  ) async {
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    return _apiClient.fetchProviderMemberInvitations(token, providerId);
  }

  @override
  Future<Result<void>> revokeProviderMemberInvitation(
    String invitationToken,
  ) async {
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    return _apiClient.revokeProviderMemberInvitation(token, invitationToken);
  }

  @override
  void clear() {
    _currentProvider = null;
    _favoriteOverrides.clear();
    notifyListeners();
  }
}
