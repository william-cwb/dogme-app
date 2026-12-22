import '../../../utils/result.dart';
import 'base_api_client.dart';
import 'model/service_request_models.dart';

/// Cliente HTTP para `/api/user-addresses` e `/api/service-requests`.
class ServiceRequestApiClient extends BaseApiClient {
  ServiceRequestApiClient({
    super.baseUrl,
    super.clientFactory,
    super.localeProvider,
  });

  Future<Result<List<UserAddressModel>>> fetchUserAddresses({
    required String token,
  }) {
    return requestJson<List<UserAddressModel>>(
      method: 'GET',
      path: '/user-addresses',
      token: token,
      onSuccess: (body, _) {
        final list = tryDecodeList(body);
        if (list == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(
          list
              .whereType<Map<String, dynamic>>()
              .map(UserAddressModel.fromJson)
              .toList(),
        );
      },
    );
  }

  Future<Result<UserAddressModel>> createUserAddress({
    required String token,
    required CreateUserAddressRequest request,
  }) {
    return requestJson<UserAddressModel>(
      method: 'POST',
      path: '/user-addresses',
      token: token,
      body: request.toJson(),
      onSuccess: (body, _) {
        final map = tryDecodeMap(body);
        if (map == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(UserAddressModel.fromJson(map));
      },
    );
  }

  Future<Result<void>> deleteUserAddress({
    required String token,
    required String addressId,
  }) {
    return requestJson<void>(
      method: 'DELETE',
      path: '/user-addresses/$addressId',
      token: token,
      onSuccess: (_, _) => const Result.ok(null),
    );
  }

  Future<Result<List<ServiceRequestModel>>> fetchServiceRequests({
    required String token,
    ServiceRequestHiringMode? hiringMode,
    bool? isUrgent,
    String? status,
  }) {
    return requestJson<List<ServiceRequestModel>>(
      method: 'GET',
      path: '/service-requests',
      token: token,
      queryParameters: {
        'per_page': '50',
        if (hiringMode != null) 'hiring_mode': hiringMode.apiValue,
        if (isUrgent != null) 'is_urgent': isUrgent ? '1' : '0',
        if (status != null && status.isNotEmpty) 'status': status,
      },
      onSuccess: (body, _) {
        final map = tryDecodeMap(body);
        final rawList = map?['data'] ?? tryDecodeList(body);
        if (rawList is! List) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(
          rawList
              .whereType<Map<String, dynamic>>()
              .map(ServiceRequestModel.fromJson)
              .toList(),
        );
      },
    );
  }

  Future<Result<List<ServiceRequestModel>>> fetchProviderServiceRequests({
    required String token,
    required String providerId,
    ServiceRequestHiringMode? hiringMode,
    bool? isUrgent,
    String? status,
  }) {
    return requestJson<List<ServiceRequestModel>>(
      method: 'GET',
      path: '/providers/$providerId/service-requests',
      token: token,
      queryParameters: {
        'per_page': '50',
        if (hiringMode != null) 'hiring_mode': hiringMode.apiValue,
        if (isUrgent != null) 'is_urgent': isUrgent ? '1' : '0',
        if (status != null && status.isNotEmpty) 'status': status,
      },
      onSuccess: (body, _) {
        final map = tryDecodeMap(body);
        final rawList = map?['data'] ?? tryDecodeList(body);
        if (rawList is! List) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(
          rawList
              .whereType<Map<String, dynamic>>()
              .map(ServiceRequestModel.fromJson)
              .toList(),
        );
      },
    );
  }

  Future<Result<ServiceRequestModel>> createServiceRequest({
    required String token,
    required CreateServiceRequestInput input,
  }) {
    return requestJson<ServiceRequestModel>(
      method: 'POST',
      path: '/service-requests',
      token: token,
      body: input.toJson(),
      onSuccess: (body, _) {
        final map = tryDecodeMap(body);
        if (map == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(ServiceRequestModel.fromJson(map));
      },
    );
  }

  Future<Result<ServiceRequestModel>> cancelServiceRequest({
    required String token,
    required String requestId,
  }) {
    return requestJson<ServiceRequestModel>(
      method: 'PATCH',
      path: '/service-requests/$requestId/cancel',
      token: token,
      onSuccess: (body, _) {
        final map = tryDecodeMap(body);
        if (map == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(ServiceRequestModel.fromJson(map));
      },
    );
  }
}
