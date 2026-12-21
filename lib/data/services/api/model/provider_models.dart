import 'dart:typed_data';

/// Tipos de fornecedor suportados pela API (`StoreProviderRequest::rules()['type']`).
enum ProviderType {
  individual('individual'),
  organization('organization');

  const ProviderType(this.apiValue);

  final String apiValue;

  static ProviderType fromApi(String? value) {
    return value == 'organization'
        ? ProviderType.organization
        : ProviderType.individual;
  }
}

/// Profissional da equipe visível publicamente em estabelecimentos (`organization`).
class PublicProviderMemberModel {
  const PublicProviderMemberModel({
    required this.id,
    required this.displayName,
    required this.role,
    this.professionalLicense,
    this.avatarUrl,
  });

  final String id;
  final String displayName;
  final String role;
  final String? professionalLicense;
  final String? avatarUrl;

  factory PublicProviderMemberModel.fromJson(Map<String, dynamic> json) {
    String? clean(dynamic raw) {
      if (raw is String && raw.trim().isNotEmpty) return raw.trim();
      return null;
    }

    return PublicProviderMemberModel(
      id: (json['id'] ?? '').toString(),
      displayName: (json['display_name'] ?? '').toString(),
      role: (json['role'] ?? 'staff').toString(),
      professionalLicense: clean(json['professional_license']),
      avatarUrl: clean(json['avatar_url']),
    );
  }
}

/// Fornecedor retornado por `ProviderResource`.
class ProviderModel {
  const ProviderModel({
    required this.id,
    required this.userId,
    required this.tenantId,
    required this.type,
    required this.businessName,
    this.displayName,
    this.businessDocument = '',
    required this.status,
    this.description,
    this.avatarUrl,
    this.thumbnailUrl,
    this.averageRating = 0.0,
    this.reviewsCount = 0,
    this.responseRate = 0.0,
    this.isSponsored = false,
    this.isNew = false,
    this.isAvailableNow = false,
    this.isUnlocked = false,
    this.isFavorited = false,
    this.distanceKm,
    this.createdAt,
    this.updatedAt,
    this.services = const [],
    this.locations = const [],
    this.documents = const [],
    this.teamMembers = const [],
  });

  final String id;
  final String userId;
  final String tenantId;
  final ProviderType type;
  final String businessName;
  final String? displayName;
  final String businessDocument;
  final String status;
  final String? description;
  final String? avatarUrl;
  final String? thumbnailUrl;
  final double averageRating;
  final int reviewsCount;
  final double responseRate;
  final bool isSponsored;
  final bool isNew;
  final bool isAvailableNow;
  final bool isUnlocked;
  final bool isFavorited;
  final double? distanceKm;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<ProviderServiceModel> services;
  final List<ProviderLocationModel> locations;
  final List<ProviderDocumentModel> documents;
  final List<PublicProviderMemberModel> teamMembers;

  /// Nome exibido ao tutor (já mascarado pela API para individuais pré-desbloqueio).
  String get publicDisplayName {
    final preferred = displayName?.trim() ?? '';
    return preferred.isNotEmpty ? preferred : businessName;
  }

  ProviderModel copyWith({bool? isFavorited}) {
    return ProviderModel(
      id: id,
      userId: userId,
      tenantId: tenantId,
      type: type,
      businessName: businessName,
      displayName: displayName,
      businessDocument: businessDocument,
      status: status,
      description: description,
      avatarUrl: avatarUrl,
      thumbnailUrl: thumbnailUrl,
      averageRating: averageRating,
      reviewsCount: reviewsCount,
      responseRate: responseRate,
      isSponsored: isSponsored,
      isNew: isNew,
      isAvailableNow: isAvailableNow,
      isUnlocked: isUnlocked,
      isFavorited: isFavorited ?? this.isFavorited,
      distanceKm: distanceKm,
      createdAt: createdAt,
      updatedAt: updatedAt,
      services: services,
      locations: locations,
      documents: documents,
      teamMembers: teamMembers,
    );
  }

  /// Menor preço base entre os serviços carregados, ou null se não houver.
  double? get lowestBasePrice {
    double? minPrice;
    for (final service in services) {
      final price = service.basePrice;
      if (price != null && (minPrice == null || price < minPrice)) {
        minPrice = price;
      }
    }
    return minPrice;
  }

  factory ProviderModel.fromJson(Map<String, dynamic> json) {
    DateTime? tryParseDate(dynamic raw) {
      if (raw is String && raw.trim().isNotEmpty) {
        return DateTime.tryParse(raw.trim());
      }
      return null;
    }

    String? nullableString(dynamic raw) {
      if (raw == null) return null;
      final value = raw.toString().trim();
      return value.isEmpty ? null : value;
    }

    double parseDouble(dynamic raw, [double fallback = 0.0]) {
      if (raw is num) return raw.toDouble();
      if (raw is String) return double.tryParse(raw.trim()) ?? fallback;
      return fallback;
    }

    double? parseNullableDouble(dynamic raw) {
      if (raw == null) return null;
      if (raw is num) return raw.toDouble();
      if (raw is String) return double.tryParse(raw.trim());
      return null;
    }

    int parseInt(dynamic raw, [int fallback = 0]) {
      if (raw is int) return raw;
      if (raw is num) return raw.toInt();
      if (raw is String) return int.tryParse(raw.trim()) ?? fallback;
      return fallback;
    }

    final rawServices = json['services'];
    final services = rawServices is List
        ? rawServices
              .whereType<Map<String, dynamic>>()
              .map(ProviderServiceModel.fromJson)
              .toList()
        : const <ProviderServiceModel>[];

    final rawLocations = json['locations'];
    final locations = rawLocations is List
        ? rawLocations
              .whereType<Map<String, dynamic>>()
              .map(ProviderLocationModel.fromJson)
              .toList()
        : const <ProviderLocationModel>[];

    final rawDocs = json['documents'];
    final documents = rawDocs is List
        ? rawDocs
              .whereType<Map<String, dynamic>>()
              .map(ProviderDocumentModel.fromJson)
              .toList()
        : const <ProviderDocumentModel>[];

    final rawTeam = json['team_members'];
    final teamMembers = rawTeam is List
        ? rawTeam
              .whereType<Map<String, dynamic>>()
              .map(PublicProviderMemberModel.fromJson)
              .toList()
        : const <PublicProviderMemberModel>[];

    return ProviderModel(
      id: (json['id'] ?? '').toString(),
      userId: (json['user_id'] ?? '').toString(),
      tenantId: (json['tenant_id'] ?? '').toString(),
      type: ProviderType.fromApi(json['type'] as String?),
      businessName: (json['business_name'] ?? '').toString(),
      displayName: nullableString(json['display_name']),
      businessDocument: (json['business_document'] ?? '').toString(),
      status: (json['status'] ?? 'under_review').toString(),
      description: nullableString(json['description']),
      avatarUrl: nullableString(json['avatar_url']),
      thumbnailUrl: nullableString(json['thumbnail_url']),
      averageRating: parseDouble(json['average_rating']),
      reviewsCount: parseInt(json['reviews_count']),
      responseRate: parseDouble(json['response_rate']),
      isSponsored: json['is_sponsored'] == true,
      isNew: json['is_new'] == true,
      isAvailableNow: json['is_available_now'] == true,
      isUnlocked: json['is_unlocked'] == true,
      isFavorited: json['is_favorited'] == true,
      distanceKm: parseNullableDouble(json['distance_km']),
      createdAt: tryParseDate(json['created_at']),
      updatedAt: tryParseDate(json['updated_at']),
      services: services,
      locations: locations,
      documents: documents,
      teamMembers: teamMembers,
    );
  }
}

/// Parâmetros de busca para `GET /api/providers`.
class ProviderSearchQuery {
  const ProviderSearchQuery({
    this.tenantId,
    this.search,
    this.catalogServiceId,
    this.modality,
    this.providerType,
    this.petId,
    this.minRating,
    this.urgent = false,
    this.availableOnly = false,
    this.latitude,
    this.longitude,
    this.radiusKm,
    this.sort,
    this.favoritesOnly = false,
    this.page = 1,
    this.perPage = 15,
  });

  final String? tenantId;
  final String? search;
  final String? catalogServiceId;
  final ServiceModality? modality;
  final ProviderType? providerType;
  final String? petId;
  final double? minRating;
  final bool urgent;
  final bool availableOnly;
  final double? latitude;
  final double? longitude;
  final double? radiusKm;
  final String? sort;
  final bool favoritesOnly;
  final int page;
  final int perPage;

  Map<String, String> toQueryParameters() {
    final params = <String, String>{
      'filter[status]': 'active',
      'include': 'services.catalogService,locations',
      'page': page.toString(),
      'per_page': perPage.toString(),
    };

    final trimmedTenant = tenantId?.trim() ?? '';
    if (trimmedTenant.isNotEmpty) {
      params['tenant_id'] = trimmedTenant;
    }

    final trimmedSearch = search?.trim() ?? '';
    if (trimmedSearch.isNotEmpty) {
      params['search_type'] = 'all';
      params['search'] = trimmedSearch;
    }

    final trimmedService = catalogServiceId?.trim() ?? '';
    if (trimmedService.isNotEmpty) {
      params['catalog_service_id'] = trimmedService;
    }

    final isRemote = modality == ServiceModality.remote;
    if (modality != null) {
      params['modality'] = modality!.apiValue;
    }

    if (providerType != null) {
      params['filter[type]'] = providerType!.apiValue;
    }

    final trimmedPet = petId?.trim() ?? '';
    if (trimmedPet.isNotEmpty) {
      params['pet_id'] = trimmedPet;
    }

    if (minRating != null && minRating! > 0) {
      params['min_rating'] = minRating!.toString();
    }

    if (urgent) {
      params['urgent'] = '1';
      if (availableOnly) {
        params['available_only'] = '1';
      }
    }

    // Serviços remotos não usam localização.
    if (!isRemote && latitude != null && longitude != null) {
      params['lat'] = latitude!.toString();
      params['lng'] = longitude!.toString();
      if (radiusKm != null && radiusKm! > 0) {
        params['radius_km'] = radiusKm!.toString();
      }
    }

    final trimmedSort = sort?.trim() ?? '';
    if (trimmedSort.isNotEmpty && !(isRemote && trimmedSort == 'distance')) {
      params['sort'] = trimmedSort;
    }

    if (favoritesOnly) {
      params['favorites_only'] = '1';
    }

    return params;
  }
}

/// Página de resultados de `GET /api/providers`.
class ProviderSearchPage {
  const ProviderSearchPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  final List<ProviderModel> items;
  final int currentPage;
  final int lastPage;
  final int total;

  bool get hasMore => currentPage < lastPage;
}

/// Payload enviado para `PUT /api/providers/{provider}`.
class UpdateProviderRequest {
  const UpdateProviderRequest({
    required this.type,
    required this.businessName,
    required this.businessDocument,
    this.description,
  });

  final ProviderType type;
  final String businessName;
  final String businessDocument;
  final String? description;

  Map<String, dynamic> toJson() {
    final cleanedDescription = description?.trim();
    return {
      'type': type.apiValue,
      'business_name': businessName.trim(),
      'business_document': businessDocument.trim(),
      'description': (cleanedDescription != null && cleanedDescription.isNotEmpty)
          ? cleanedDescription
          : null,
    };
  }
}

/// Payload enviado para `POST /api/providers`.
class CreateProviderRequest {
  const CreateProviderRequest({
    required this.type,
    required this.businessName,
    required this.businessDocument,
    this.description,
    this.tenantId,
  });

  final ProviderType type;
  final String businessName;
  final String businessDocument;
  final String? description;
  final String? tenantId;

  Map<String, dynamic> toJson() {
    final cleanedDescription = description?.trim();
    return {
      'type': type.apiValue,
      'business_name': businessName.trim(),
      'business_document': businessDocument.trim(),
      if (cleanedDescription != null && cleanedDescription.isNotEmpty)
        'description': cleanedDescription,
      if (tenantId != null && tenantId!.isNotEmpty) 'tenant_id': tenantId,
    };
  }
}

/// Modalidades suportadas em `StoreProviderServiceRequest`.
enum ServiceModality {
  atHome('at_home'),
  onSite('on_site'),
  remote('remote');

  const ServiceModality(this.apiValue);

  final String apiValue;

  static ServiceModality fromApi(String? value) {
    return switch (value) {
      'on_site' => ServiceModality.onSite,
      'remote' => ServiceModality.remote,
      _ => ServiceModality.atHome,
    };
  }
}

/// Serviço vinculado ao fornecedor retornado por `ProviderServiceResource`.
class ProviderServiceModel {
  const ProviderServiceModel({
    required this.id,
    required this.providerId,
    required this.catalogServiceId,
    required this.modality,
    required this.status,
    this.catalogServiceName,
    this.basePrice,
    this.durationMinutes,
  });

  final String id;
  final String providerId;
  final String catalogServiceId;
  final ServiceModality modality;
  final String status;
  final String? catalogServiceName;
  final double? basePrice;
  final int? durationMinutes;

  String get displayName =>
      (catalogServiceName != null && catalogServiceName!.trim().isNotEmpty)
      ? catalogServiceName!.trim()
      : catalogServiceId;

  factory ProviderServiceModel.fromJson(Map<String, dynamic> json) {
    final catalogService = json['catalog_service'];
    String? serviceName;
    if (catalogService is Map<String, dynamic>) {
      final rawName = catalogService['name'];
      if (rawName is String && rawName.trim().isNotEmpty) {
        serviceName = rawName.trim();
      }
    }

    double? parseNullableDouble(dynamic raw) {
      if (raw == null) return null;
      if (raw is num) return raw.toDouble();
      if (raw is String) return double.tryParse(raw.trim());
      return null;
    }

    int? parseNullableInt(dynamic raw) {
      if (raw == null) return null;
      if (raw is int) return raw;
      if (raw is num) return raw.toInt();
      if (raw is String) return int.tryParse(raw.trim());
      return null;
    }

    return ProviderServiceModel(
      id: (json['id'] ?? '').toString(),
      providerId: (json['provider_id'] ?? '').toString(),
      catalogServiceId: (json['catalog_service_id'] ?? '').toString(),
      modality: ServiceModality.fromApi(json['modality'] as String?),
      status: (json['status'] ?? 'active').toString(),
      catalogServiceName: serviceName,
      basePrice: parseNullableDouble(json['base_price']),
      durationMinutes: parseNullableInt(json['duration_minutes']),
    );
  }
}

/// Tipo de documento exigido por um serviço do catálogo.
class CatalogDocumentTypeModel {
  const CatalogDocumentTypeModel({
    required this.id,
    required this.code,
    required this.name,
    this.description,
    this.isRequired = true,
  });

  final String id;
  final String code;
  final String name;
  final String? description;
  final bool isRequired;

  factory CatalogDocumentTypeModel.fromJson(Map<String, dynamic> json) {
    final rawDesc = json['description'];
    final desc = rawDesc is String && rawDesc.trim().isNotEmpty
        ? rawDesc.trim()
        : null;

    return CatalogDocumentTypeModel(
      id: (json['id'] ?? '').toString(),
      code: (json['code'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      description: desc,
      isRequired: json['is_required'] != false,
    );
  }
}

/// Serviço do catálogo retornado por `GET /api/catalog-services?with_document_types=1`.
class CatalogServiceOption {
  const CatalogServiceOption({
    required this.id,
    required this.subcategoryId,
    required this.name,
    this.description,
    this.acceptsUrgency = false,
    this.documentTypes = const [],
  });

  final String id;
  final String subcategoryId;
  final String name;
  final String? description;
  final bool acceptsUrgency;
  final List<CatalogDocumentTypeModel> documentTypes;

  factory CatalogServiceOption.fromJson(Map<String, dynamic> json) {
    final rawDesc = json['description'];
    final desc = rawDesc is String && rawDesc.trim().isNotEmpty
        ? rawDesc.trim()
        : null;
    final rawDocs = json['document_types'];
    final docs = rawDocs is List
        ? rawDocs
              .whereType<Map<String, dynamic>>()
              .map(CatalogDocumentTypeModel.fromJson)
              .toList()
        : const <CatalogDocumentTypeModel>[];

    return CatalogServiceOption(
      id: (json['id'] ?? '').toString(),
      subcategoryId: (json['subcategory_id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      description: desc,
      acceptsUrgency: json['accepts_urgency'] == true,
      documentTypes: docs,
    );
  }
}

/// Payload enviado para `POST /api/providers/{provider}/services`.
class CreateProviderServiceRequest {
  const CreateProviderServiceRequest({
    required this.catalogServiceId,
    this.modality = ServiceModality.atHome,
  });

  final String catalogServiceId;
  final ServiceModality modality;

  Map<String, dynamic> toJson() {
    return {
      'catalog_service_id': catalogServiceId,
      'modality': modality.apiValue,
    };
  }
}

/// Arquivo selecionado para upload em `POST /api/providers/{provider}/documents`.
class ProviderDocumentFile {
  const ProviderDocumentFile({
    required this.bytes,
    required this.filename,
    this.mimeType = 'image/jpeg',
  });

  final Uint8List bytes;
  final String filename;
  final String mimeType;
}

/// Documento retornado por `ProviderDocumentResource`.
class ProviderDocumentModel {
  const ProviderDocumentModel({
    required this.id,
    required this.providerId,
    required this.documentTypeId,
    required this.type,
    required this.status,
    this.notes,
    this.reviewedAt,
    this.documentTypeCode,
    this.documentTypeName,
  });

  final String id;
  final String providerId;
  final String documentTypeId;
  final String type;
  final String status;
  final String? notes;
  final String? reviewedAt;
  final String? documentTypeCode;
  final String? documentTypeName;

  bool get isRejected => status == 'rejected';
  bool get isApproved => status == 'approved';
  bool get isPending => status == 'pending';

  factory ProviderDocumentModel.fromJson(Map<String, dynamic> json) {
    final rawNotes = json['notes'];
    final notes = rawNotes is String && rawNotes.trim().isNotEmpty
        ? rawNotes.trim()
        : null;
    final rawReviewedAt = json['reviewed_at'];
    final reviewedAt = rawReviewedAt is String && rawReviewedAt.trim().isNotEmpty
        ? rawReviewedAt.trim()
        : null;

    String? docCode;
    String? docName;
    final rawDocType = json['document_type'];
    if (rawDocType is Map<String, dynamic>) {
      final codeVal = rawDocType['code'];
      if (codeVal is String && codeVal.trim().isNotEmpty) {
        docCode = codeVal.trim();
      }
      final nameVal = rawDocType['name'];
      if (nameVal is String && nameVal.trim().isNotEmpty) {
        docName = nameVal.trim();
      }
    }

    return ProviderDocumentModel(
      id: (json['id'] ?? '').toString(),
      providerId: (json['provider_id'] ?? '').toString(),
      documentTypeId: (json['document_type_id'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      status: (json['status'] ?? 'pending').toString(),
      notes: notes,
      reviewedAt: reviewedAt,
      documentTypeCode: docCode,
      documentTypeName: docName,
    );
  }
}

/// Papéis suportados para membros de estabelecimentos (`organization`).
enum ProviderMemberRole {
  manager('manager'),
  staff('staff');

  const ProviderMemberRole(this.apiValue);

  final String apiValue;

  static ProviderMemberRole fromApi(String? value) {
    return value == 'manager'
        ? ProviderMemberRole.manager
        : ProviderMemberRole.staff;
  }
}

/// Local / endereço de atendimento do fornecedor (`ProviderLocationResource`).
class ProviderLocationModel {
  const ProviderLocationModel({
    required this.id,
    required this.providerId,
    required this.name,
    this.phone,
    this.status = 'active',
    this.isDefault = false,
    required this.street,
    this.number,
    this.complement,
    this.neighborhood,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
    this.serviceAllDays = false,
    this.latitude,
    this.longitude,
  });

  final String id;
  final String providerId;
  final String name;
  final String? phone;
  final String status;
  final bool isDefault;
  final String street;
  final String? number;
  final String? complement;
  final String? neighborhood;
  final String city;
  final String state;
  final String postalCode;
  final String country;
  final bool serviceAllDays;
  final double? latitude;
  final double? longitude;

  bool get isActive => status == 'active';

  /// Localização segura pré-desbloqueio: apenas bairro e cidade (sem rua, número, CEP ou telefone).
  String get publicLocationLabel {
    final parts = <String>[
      if (neighborhood != null && neighborhood!.trim().isNotEmpty)
        neighborhood!.trim(),
      if (city.trim().isNotEmpty) city.trim(),
    ];
    if (parts.isNotEmpty) {
      return parts.join(', ');
    }
    return state.trim();
  }

  String get formattedAddress {
    final parts = <String>[
      if (number != null && number!.isNotEmpty) '$street, $number' else street,
      if (neighborhood != null && neighborhood!.isNotEmpty) neighborhood!,
      '$city - $state',
      if (postalCode.isNotEmpty) postalCode,
    ];
    return parts.join(' · ');
  }

  factory ProviderLocationModel.fromJson(Map<String, dynamic> json) {
    String? clean(dynamic raw) {
      if (raw is String && raw.trim().isNotEmpty) return raw.trim();
      return null;
    }

    double? parseDouble(dynamic raw) {
      if (raw is num) return raw.toDouble();
      if (raw is String) return double.tryParse(raw.trim());
      return null;
    }

    return ProviderLocationModel(
      id: (json['id'] ?? '').toString(),
      providerId: (json['provider_id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      phone: clean(json['phone']),
      status: (json['status'] ?? 'active').toString(),
      isDefault: json['is_default'] == true,
      street: (json['street'] ?? '').toString(),
      number: clean(json['number']),
      complement: clean(json['complement']),
      neighborhood: clean(json['neighborhood']),
      city: (json['city'] ?? '').toString(),
      state: (json['state'] ?? '').toString(),
      postalCode: (json['postal_code'] ?? '').toString(),
      country: (json['country'] ?? '').toString(),
      serviceAllDays: json['service_all_days'] == true,
      latitude: parseDouble(json['latitude']),
      longitude: parseDouble(json['longitude']),
    );
  }
}

/// Payload para criar ou atualizar um local do fornecedor.
class SaveProviderLocationRequest {
  const SaveProviderLocationRequest({
    required this.name,
    this.phone,
    this.status = 'active',
    this.isDefault = false,
    this.serviceAllDays = false,
    required this.street,
    this.number,
    this.complement,
    this.neighborhood,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
  });

  final String name;
  final String? phone;
  final String status;
  final bool isDefault;
  final bool serviceAllDays;
  final String street;
  final String? number;
  final String? complement;
  final String? neighborhood;
  final String city;
  final String state;
  final String postalCode;
  final String country;

  Map<String, dynamic> toJson() {
    String? clean(String? value) {
      if (value == null) return null;
      final trimmed = value.trim();
      return trimmed.isEmpty ? null : trimmed;
    }

    return {
      'name': name.trim(),
      'phone': clean(phone),
      'status': status,
      'is_default': isDefault,
      'service_all_days': serviceAllDays,
      'street': street.trim(),
      'number': clean(number),
      'complement': clean(complement),
      'neighborhood': clean(neighborhood),
      'city': city.trim(),
      'state': state.trim(),
      'postal_code': postalCode.trim(),
      'country': country.trim(),
    };
  }
}

/// Membro vinculado a um estabelecimento (`ProviderMemberResource`).
class ProviderMemberModel {
  const ProviderMemberModel({
    required this.id,
    required this.providerId,
    required this.userId,
    required this.role,
    this.professionalLicense,
    required this.status,
    required this.userName,
    required this.userEmail,
    this.userAvatarUrl,
  });

  final String id;
  final String providerId;
  final String userId;
  final ProviderMemberRole role;
  final String? professionalLicense;
  final String status;
  final String userName;
  final String userEmail;
  final String? userAvatarUrl;

  bool get isActive => status == 'active';

  factory ProviderMemberModel.fromJson(Map<String, dynamic> json) {
    String? clean(dynamic raw) {
      if (raw is String && raw.trim().isNotEmpty) return raw.trim();
      return null;
    }

    final rawUser = json['user'];
    final userMap = rawUser is Map<String, dynamic> ? rawUser : const {};

    return ProviderMemberModel(
      id: (json['id'] ?? '').toString(),
      providerId: (json['provider_id'] ?? '').toString(),
      userId: (json['user_id'] ?? '').toString(),
      role: ProviderMemberRole.fromApi(json['role']?.toString()),
      professionalLicense: clean(json['professional_license']),
      status: (json['status'] ?? 'active').toString(),
      userName: (userMap['name'] ?? '').toString(),
      userEmail: (userMap['email'] ?? '').toString(),
      userAvatarUrl: clean(userMap['avatar_url']),
    );
  }
}

/// Convite pendente para membro de equipe (`UserInvitationResource`).
class ProviderMemberInvitationModel {
  const ProviderMemberInvitationModel({
    required this.id,
    this.token,
    required this.email,
    required this.role,
    this.professionalLicense,
    required this.status,
    this.canRevoke = false,
  });

  final String id;
  final String? token;
  final String email;
  final ProviderMemberRole role;
  final String? professionalLicense;
  final String status;
  final bool canRevoke;

  factory ProviderMemberInvitationModel.fromJson(Map<String, dynamic> json) {
    String? clean(dynamic raw) {
      if (raw is String && raw.trim().isNotEmpty) return raw.trim();
      return null;
    }

    final rawMeta = json['metadata'];
    final meta = rawMeta is Map<String, dynamic> ? rawMeta : const {};

    return ProviderMemberInvitationModel(
      id: (json['id'] ?? '').toString(),
      token: clean(json['token']),
      email: (json['email'] ?? '').toString(),
      role: ProviderMemberRole.fromApi(meta['role']?.toString()),
      professionalLicense: clean(meta['professional_license']),
      status: (json['effective_status'] ?? json['status'] ?? 'pending')
          .toString(),
      canRevoke: json['can_revoke'] == true,
    );
  }
}

/// Payload para convidar novo membro para o estabelecimento.
class InviteProviderMemberRequest {
  const InviteProviderMemberRequest({
    required this.email,
    required this.role,
    this.professionalLicense,
  });

  final String email;
  final ProviderMemberRole role;
  final String? professionalLicense;

  Map<String, dynamic> toJson() {
    final license = professionalLicense?.trim();
    return {
      'email': email.trim().toLowerCase(),
      'role': role.apiValue,
      if (license != null && license.isNotEmpty)
        'professional_license': license,
    };
  }
}

/// Payload para atualizar papel, status ou registro profissional de um membro.
class UpdateProviderMemberRequest {
  const UpdateProviderMemberRequest({
    this.role,
    this.status,
    this.professionalLicense,
    this.includeProfessionalLicense = false,
  });

  final ProviderMemberRole? role;
  final String? status;
  final String? professionalLicense;
  final bool includeProfessionalLicense;

  Map<String, dynamic> toJson() {
    final trimmedLicense = professionalLicense?.trim();
    return {
      if (role != null) 'role': role!.apiValue,
      if (status != null) 'status': status,
      if (includeProfessionalLicense)
        'professional_license':
            (trimmedLicense == null || trimmedLicense.isEmpty)
            ? null
            : trimmedLicense,
    };
  }
}
