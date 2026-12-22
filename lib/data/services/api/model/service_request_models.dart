import 'provider_models.dart';

/// As 2 formas de contratação: busca direta ou publicação.
/// A urgência é um interruptor (`isUrgent`) aplicável a qualquer solicitação.
enum ServiceRequestHiringMode {
  direct('direct'),
  publication('publication');

  const ServiceRequestHiringMode(this.apiValue);

  final String apiValue;

  static ServiceRequestHiringMode fromApi(String? value) {
    return value == 'direct'
        ? ServiceRequestHiringMode.direct
        : ServiceRequestHiringMode.publication;
  }
}

/// Modalidade da solicitação (`either` = em domicílio ou no estabelecimento).
enum ServiceRequestModality {
  atHome('at_home'),
  onSite('on_site'),
  remote('remote'),
  either('either');

  const ServiceRequestModality(this.apiValue);

  final String apiValue;

  bool get requiresUserAddress =>
      this == ServiceRequestModality.atHome ||
      this == ServiceRequestModality.either;

  static ServiceRequestModality fromApi(String? value) {
    return switch (value) {
      'at_home' => ServiceRequestModality.atHome,
      'on_site' => ServiceRequestModality.onSite,
      'remote' => ServiceRequestModality.remote,
      'either' => ServiceRequestModality.either,
      _ => ServiceRequestModality.atHome,
    };
  }

  static ServiceRequestModality fromServiceModality(ServiceModality modality) {
    return switch (modality) {
      ServiceModality.atHome => ServiceRequestModality.atHome,
      ServiceModality.onSite => ServiceRequestModality.onSite,
      ServiceModality.remote => ServiceRequestModality.remote,
    };
  }
}

/// Endereço cadastrado pelo usuário (`UserAddressResource`).
class UserAddressModel {
  const UserAddressModel({
    required this.id,
    required this.name,
    required this.street,
    this.number,
    this.complement,
    this.neighborhood,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
    this.isDefault = false,
  });

  final String id;
  final String name;
  final String street;
  final String? number;
  final String? complement;
  final String? neighborhood;
  final String city;
  final String state;
  final String postalCode;
  final String country;
  final bool isDefault;

  String get formattedLine {
    final streetPart = (number != null && number!.trim().isNotEmpty)
        ? '$street, ${number!.trim()}'
        : street;
    final parts = <String>[
      if (streetPart.trim().isNotEmpty) streetPart.trim(),
      if (neighborhood != null && neighborhood!.trim().isNotEmpty)
        neighborhood!.trim(),
      if (city.trim().isNotEmpty)
        state.trim().isNotEmpty ? '$city - $state' : city,
    ];
    return parts.join(' · ');
  }

  /// Resumo público (bairro · cidade - UF), usado na visão pré-desbloqueio.
  String get publicLocationLabel {
    final parts = <String>[
      if (neighborhood != null && neighborhood!.trim().isNotEmpty)
        neighborhood!.trim(),
      if (city.trim().isNotEmpty)
        state.trim().isNotEmpty ? '$city - $state' : city,
    ];
    return parts.join(' · ');
  }

  factory UserAddressModel.fromJson(Map<String, dynamic> json) {
    String? clean(dynamic raw) {
      if (raw is String && raw.trim().isNotEmpty) return raw.trim();
      return null;
    }

    return UserAddressModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      street: (json['street'] ?? '').toString(),
      number: clean(json['number']),
      complement: clean(json['complement']),
      neighborhood: clean(json['neighborhood']),
      city: (json['city'] ?? '').toString(),
      state: (json['state'] ?? '').toString(),
      postalCode: (json['postal_code'] ?? '').toString(),
      country: (json['country'] ?? '').toString(),
      isDefault: json['is_default'] == true,
    );
  }
}

/// Payload para `POST /api/user-addresses`.
class CreateUserAddressRequest {
  const CreateUserAddressRequest({
    required this.name,
    required this.street,
    this.number,
    this.complement,
    this.neighborhood,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
    this.isDefault = false,
  });

  final String name;
  final String street;
  final String? number;
  final String? complement;
  final String? neighborhood;
  final String city;
  final String state;
  final String postalCode;
  final String country;
  final bool isDefault;

  Map<String, dynamic> toJson() {
    String? clean(String? value) {
      if (value == null) return null;
      final t = value.trim();
      return t.isEmpty ? null : t;
    }

    return {
      'name': name.trim(),
      'street': street.trim(),
      'number': clean(number),
      'complement': clean(complement),
      'neighborhood': clean(neighborhood),
      'city': city.trim(),
      'state': state.trim(),
      'postal_code': postalCode.trim(),
      'country': country.trim(),
      'is_default': isDefault,
    };
  }
}

/// Solicitação de serviço criada pelo dono de pet (`ServiceRequestResource`).
class ServiceRequestModel {
  const ServiceRequestModel({
    required this.id,
    required this.petId,
    required this.catalogServiceId,
    required this.hiringMode,
    this.isUrgent = false,
    required this.modality,
    required this.description,
    required this.status,
    this.tenantId,
    this.providerId,
    this.providerServiceId,
    this.userAddressId,
    this.scheduledAt,
    this.cancelledAt,
    this.createdAt,
    this.petName,
    this.petSize,
    this.catalogServiceName,
    this.providerDisplayName,
    this.ownerDisplayName,
    this.isUnlocked = false,
    this.userAddress,
  });

  final String id;
  final String? tenantId;
  final String petId;
  final String catalogServiceId;
  final String? providerId;
  final String? providerServiceId;
  final String? userAddressId;
  final ServiceRequestHiringMode hiringMode;
  final bool isUrgent;
  final ServiceRequestModality modality;
  final String description;
  final DateTime? scheduledAt;
  final String status;
  final DateTime? cancelledAt;
  final DateTime? createdAt;
  final String? petName;
  final String? petSize;
  final String? catalogServiceName;
  final String? providerDisplayName;
  final String? ownerDisplayName;
  final bool isUnlocked;
  final UserAddressModel? userAddress;

  bool get canBeCancelled => status == 'open';

  factory ServiceRequestModel.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic raw) {
      if (raw is String && raw.trim().isNotEmpty) {
        return DateTime.tryParse(raw.trim());
      }
      return null;
    }

    String? clean(dynamic raw) {
      if (raw is String && raw.trim().isNotEmpty) return raw.trim();
      return null;
    }

    final petMap = json['pet'] is Map<String, dynamic>
        ? json['pet'] as Map<String, dynamic>
        : null;
    final catalogMap = json['catalog_service'] is Map<String, dynamic>
        ? json['catalog_service'] as Map<String, dynamic>
        : null;
    final providerMap = json['provider'] is Map<String, dynamic>
        ? json['provider'] as Map<String, dynamic>
        : null;
    final ownerMap = json['owner'] is Map<String, dynamic>
        ? json['owner'] as Map<String, dynamic>
        : null;
    final addressMap = json['user_address'] is Map<String, dynamic>
        ? json['user_address'] as Map<String, dynamic>
        : null;

    return ServiceRequestModel(
      id: (json['id'] ?? '').toString(),
      tenantId: clean(json['tenant_id']),
      petId: (json['pet_id'] ?? '').toString(),
      catalogServiceId: (json['catalog_service_id'] ?? '').toString(),
      providerId: clean(json['provider_id']),
      providerServiceId: clean(json['provider_service_id']),
      userAddressId: clean(json['user_address_id']),
      hiringMode: ServiceRequestHiringMode.fromApi(
        json['hiring_mode'] as String?,
      ),
      isUrgent: json['is_urgent'] == true,
      modality: ServiceRequestModality.fromApi(json['modality'] as String?),
      description: (json['description'] ?? '').toString(),
      scheduledAt: parseDate(json['scheduled_at']),
      status: (json['status'] ?? 'open').toString(),
      cancelledAt: parseDate(json['cancelled_at']),
      createdAt: parseDate(json['created_at']),
      petName: clean(petMap?['name']),
      petSize: clean(petMap?['pet_size']),
      catalogServiceName: clean(catalogMap?['name']),
      providerDisplayName:
          clean(providerMap?['display_name']) ??
          clean(providerMap?['business_name']),
      ownerDisplayName:
          clean(ownerMap?['display_name']) ?? clean(ownerMap?['name']),
      isUnlocked: json['is_unlocked'] == true,
      userAddress: addressMap != null
          ? UserAddressModel.fromJson(addressMap)
          : null,
    );
  }
}

/// Payload para `POST /api/service-requests`.
class CreateServiceRequestInput {
  const CreateServiceRequestInput({
    required this.hiringMode,
    this.isUrgent = false,
    required this.petId,
    required this.catalogServiceId,
    required this.description,
    this.providerId,
    this.modality,
    this.scheduledAt,
    this.userAddressId,
    this.tenantId,
  });

  final ServiceRequestHiringMode hiringMode;
  final bool isUrgent;
  final String petId;
  final String catalogServiceId;
  final String description;
  final String? providerId;
  final ServiceRequestModality? modality;
  final DateTime? scheduledAt;
  final String? userAddressId;
  final String? tenantId;

  Map<String, dynamic> toJson() {
    return {
      'hiring_mode': hiringMode.apiValue,
      'is_urgent': isUrgent,
      'pet_id': petId,
      'catalog_service_id': catalogServiceId,
      'description': description.trim(),
      if (providerId != null && providerId!.isNotEmpty)
        'provider_id': providerId,
      if (modality != null) 'modality': modality!.apiValue,
      if (!isUrgent && scheduledAt != null)
        'scheduled_at': scheduledAt!.toUtc().toIso8601String(),
      if (userAddressId != null && userAddressId!.isNotEmpty)
        'user_address_id': userAddressId,
      if (tenantId != null && tenantId!.isNotEmpty) 'tenant_id': tenantId,
    };
  }
}
