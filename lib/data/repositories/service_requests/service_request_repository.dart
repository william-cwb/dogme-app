import 'package:flutter/foundation.dart';

import '../../../utils/result.dart';
import '../../services/api/model/service_request_models.dart';

/// Contrato do repositório de solicitações de serviço e endereços do dono de pet.
abstract class ServiceRequestRepository extends ChangeNotifier {
  List<ServiceRequestModel> get requests;
  List<ServiceRequestModel> get providerRequests;
  List<UserAddressModel> get addresses;

  Future<Result<List<UserAddressModel>>> loadUserAddresses();

  Future<Result<UserAddressModel>> createUserAddress(
    CreateUserAddressRequest request,
  );

  Future<Result<void>> deleteUserAddress(String addressId);

  Future<Result<List<ServiceRequestModel>>> loadServiceRequests({
    ServiceRequestHiringMode? hiringMode,
    bool? isUrgent,
    String? status,
  });

  Future<Result<List<ServiceRequestModel>>> loadProviderServiceRequests({
    required String providerId,
    ServiceRequestHiringMode? hiringMode,
    bool? isUrgent,
    String? status,
  });

  Future<Result<ServiceRequestModel>> createServiceRequest(
    CreateServiceRequestInput input,
  );

  Future<Result<ServiceRequestModel>> cancelServiceRequest(String requestId);

  void clear();
}
