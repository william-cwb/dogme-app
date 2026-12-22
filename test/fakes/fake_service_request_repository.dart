import 'package:dogme_app/data/repositories/service_requests/service_request_repository.dart';
import 'package:dogme_app/data/services/api/model/service_request_models.dart';
import 'package:dogme_app/utils/result.dart';

class FakeServiceRequestRepository extends ServiceRequestRepository {
  FakeServiceRequestRepository({
    List<ServiceRequestModel>? initialRequests,
    List<ServiceRequestModel>? initialProviderRequests,
    List<UserAddressModel>? initialAddresses,
    this.createError,
    this.cancelError,
    this.providerLoadError,
  }) : _requests = List<ServiceRequestModel>.from(initialRequests ?? const []),
       _providerRequests = List<ServiceRequestModel>.from(
         initialProviderRequests ?? const [],
       ),
       _addresses = List<UserAddressModel>.from(initialAddresses ?? const []);

  final List<ServiceRequestModel> _requests;
  final List<ServiceRequestModel> _providerRequests;
  final List<UserAddressModel> _addresses;
  final List<CreateServiceRequestInput> createdInputs = [];
  final List<CreateUserAddressRequest> createdAddresses = [];
  String? createError;
  String? cancelError;
  String? providerLoadError;
  int _seq = 0;

  @override
  List<ServiceRequestModel> get requests => List.unmodifiable(_requests);

  @override
  List<ServiceRequestModel> get providerRequests =>
      List.unmodifiable(_providerRequests);

  @override
  List<UserAddressModel> get addresses => List.unmodifiable(_addresses);

  @override
  Future<Result<List<UserAddressModel>>> loadUserAddresses() async =>
      Result.ok(List.unmodifiable(_addresses));

  @override
  Future<Result<UserAddressModel>> createUserAddress(
    CreateUserAddressRequest request,
  ) async {
    createdAddresses.add(request);
    _seq++;
    final created = UserAddressModel(
      id: 'addr-$_seq',
      name: request.name,
      street: request.street,
      number: request.number,
      complement: request.complement,
      neighborhood: request.neighborhood,
      city: request.city,
      state: request.state,
      postalCode: request.postalCode,
      country: request.country,
      isDefault: request.isDefault || _addresses.isEmpty,
    );
    _addresses.insert(0, created);
    notifyListeners();
    return Result.ok(created);
  }

  @override
  Future<Result<void>> deleteUserAddress(String addressId) async {
    _addresses.removeWhere((a) => a.id == addressId);
    notifyListeners();
    return const Result.ok(null);
  }

  @override
  Future<Result<List<ServiceRequestModel>>> loadServiceRequests({
    ServiceRequestHiringMode? hiringMode,
    bool? isUrgent,
    String? status,
  }) async {
    var items = List<ServiceRequestModel>.from(_requests);
    if (hiringMode != null) {
      items = items.where((r) => r.hiringMode == hiringMode).toList();
    }
    if (isUrgent != null) {
      items = items.where((r) => r.isUrgent == isUrgent).toList();
    }
    if (status != null && status.isNotEmpty) {
      items = items.where((r) => r.status == status).toList();
    }
    return Result.ok(items);
  }

  @override
  Future<Result<List<ServiceRequestModel>>> loadProviderServiceRequests({
    required String providerId,
    ServiceRequestHiringMode? hiringMode,
    bool? isUrgent,
    String? status,
  }) async {
    if (providerLoadError != null) return Result.error(providerLoadError!);
    var items = List<ServiceRequestModel>.from(_providerRequests);
    if (hiringMode != null) {
      items = items.where((r) => r.hiringMode == hiringMode).toList();
    }
    if (isUrgent != null) {
      items = items.where((r) => r.isUrgent == isUrgent).toList();
    }
    if (status != null && status.isNotEmpty) {
      items = items.where((r) => r.status == status).toList();
    }
    return Result.ok(items);
  }

  @override
  Future<Result<ServiceRequestModel>> createServiceRequest(
    CreateServiceRequestInput input,
  ) async {
    if (createError != null) return Result.error(createError!);
    createdInputs.add(input);
    _seq++;
    final address = input.userAddressId != null
        ? _addresses.where((a) => a.id == input.userAddressId).firstOrNull
        : null;
    final created = ServiceRequestModel(
      id: 'req-$_seq',
      tenantId: input.tenantId,
      petId: input.petId,
      catalogServiceId: input.catalogServiceId,
      providerId: input.providerId,
      userAddressId: input.userAddressId,
      hiringMode: input.hiringMode,
      isUrgent: input.isUrgent,
      modality: input.modality ?? ServiceRequestModality.atHome,
      description: input.description,
      scheduledAt: input.scheduledAt,
      status: 'open',
      createdAt: DateTime.now(),
      userAddress: address,
    );
    _requests.insert(0, created);
    notifyListeners();
    return Result.ok(created);
  }

  @override
  Future<Result<ServiceRequestModel>> cancelServiceRequest(
    String requestId,
  ) async {
    if (cancelError != null) return Result.error(cancelError!);
    final idx = _requests.indexWhere((r) => r.id == requestId);
    if (idx < 0) return const Result.error('Solicitação não encontrada.');
    final current = _requests[idx];
    final updated = ServiceRequestModel(
      id: current.id,
      tenantId: current.tenantId,
      petId: current.petId,
      catalogServiceId: current.catalogServiceId,
      providerId: current.providerId,
      userAddressId: current.userAddressId,
      hiringMode: current.hiringMode,
      isUrgent: current.isUrgent,
      modality: current.modality,
      description: current.description,
      scheduledAt: current.scheduledAt,
      status: 'cancelled',
      cancelledAt: DateTime.now(),
      createdAt: current.createdAt,
      petName: current.petName,
      catalogServiceName: current.catalogServiceName,
      providerDisplayName: current.providerDisplayName,
      userAddress: current.userAddress,
    );
    _requests[idx] = updated;
    notifyListeners();
    return Result.ok(updated);
  }

  @override
  void clear() {
    _requests.clear();
    _providerRequests.clear();
    _addresses.clear();
    notifyListeners();
  }
}
