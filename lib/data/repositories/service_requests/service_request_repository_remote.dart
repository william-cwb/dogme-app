import '../../../utils/result.dart';
import '../../services/api/model/service_request_models.dart';
import '../../services/api/service_request_api_client.dart';
import '../../services/secure_storage_service.dart';
import 'service_request_repository.dart';

class ServiceRequestRepositoryRemote extends ServiceRequestRepository {
  ServiceRequestRepositoryRemote({
    required this._apiClient,
    required this._secureStorageService,
  });

  final ServiceRequestApiClient _apiClient;
  final SecureStorageService _secureStorageService;

  List<ServiceRequestModel> _requests = const [];
  List<ServiceRequestModel> _providerRequests = const [];
  List<UserAddressModel> _addresses = const [];

  @override
  List<ServiceRequestModel> get requests => List.unmodifiable(_requests);

  @override
  List<ServiceRequestModel> get providerRequests =>
      List.unmodifiable(_providerRequests);

  @override
  List<UserAddressModel> get addresses => List.unmodifiable(_addresses);

  Future<String?> _readToken() async {
    final token = await _secureStorageService.fetchToken();
    return (token != null && token.trim().isNotEmpty) ? token.trim() : null;
  }

  @override
  Future<Result<List<UserAddressModel>>> loadUserAddresses() async {
    final token = await _readToken();
    if (token == null) return const Result.error('Sesión expirada.');

    final result = await _apiClient.fetchUserAddresses(token: token);
    if (result case Ok<List<UserAddressModel>>(:final value)) {
      _addresses = value;
      notifyListeners();
    }
    return result;
  }

  @override
  Future<Result<UserAddressModel>> createUserAddress(
    CreateUserAddressRequest request,
  ) async {
    final token = await _readToken();
    if (token == null) return const Result.error('Sesión expirada.');

    final result = await _apiClient.createUserAddress(
      token: token,
      request: request,
    );
    if (result case Ok<UserAddressModel>(:final value)) {
      _addresses = [value, ..._addresses];
      notifyListeners();
    }
    return result;
  }

  @override
  Future<Result<void>> deleteUserAddress(String addressId) async {
    final token = await _readToken();
    if (token == null) return const Result.error('Sesión expirada.');

    final result = await _apiClient.deleteUserAddress(
      token: token,
      addressId: addressId,
    );
    if (result is Ok<void>) {
      _addresses = _addresses.where((a) => a.id != addressId).toList();
      notifyListeners();
    }
    return result;
  }

  @override
  Future<Result<List<ServiceRequestModel>>> loadServiceRequests({
    ServiceRequestHiringMode? hiringMode,
    bool? isUrgent,
    String? status,
  }) async {
    final token = await _readToken();
    if (token == null) return const Result.error('Sesión expirada.');

    final result = await _apiClient.fetchServiceRequests(
      token: token,
      hiringMode: hiringMode,
      isUrgent: isUrgent,
      status: status,
    );
    if (result case Ok<List<ServiceRequestModel>>(:final value)) {
      _requests = value;
      notifyListeners();
    }
    return result;
  }

  @override
  Future<Result<List<ServiceRequestModel>>> loadProviderServiceRequests({
    required String providerId,
    ServiceRequestHiringMode? hiringMode,
    bool? isUrgent,
    String? status,
  }) async {
    final token = await _readToken();
    if (token == null) return const Result.error('Sesión expirada.');

    final result = await _apiClient.fetchProviderServiceRequests(
      token: token,
      providerId: providerId,
      hiringMode: hiringMode,
      isUrgent: isUrgent,
      status: status,
    );
    if (result case Ok<List<ServiceRequestModel>>(:final value)) {
      _providerRequests = value;
      notifyListeners();
    }
    return result;
  }

  @override
  Future<Result<ServiceRequestModel>> createServiceRequest(
    CreateServiceRequestInput input,
  ) async {
    final token = await _readToken();
    if (token == null) return const Result.error('Sesión expirada.');

    final result = await _apiClient.createServiceRequest(
      token: token,
      input: input,
    );
    if (result case Ok<ServiceRequestModel>(:final value)) {
      _requests = [value, ..._requests];
      notifyListeners();
    }
    return result;
  }

  @override
  Future<Result<ServiceRequestModel>> cancelServiceRequest(
    String requestId,
  ) async {
    final token = await _readToken();
    if (token == null) return const Result.error('Sesión expirada.');

    final result = await _apiClient.cancelServiceRequest(
      token: token,
      requestId: requestId,
    );
    if (result case Ok<ServiceRequestModel>(:final value)) {
      _requests = _requests
          .map((item) => item.id == requestId ? value : item)
          .toList();
      notifyListeners();
    }
    return result;
  }

  @override
  void clear() {
    _requests = const [];
    _providerRequests = const [];
    _addresses = const [];
    notifyListeners();
  }
}
