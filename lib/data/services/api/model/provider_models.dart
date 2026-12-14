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

/// Fornecedor retornado por `ProviderResource`.
class ProviderModel {
  const ProviderModel({
    required this.id,
    required this.userId,
    required this.tenantId,
    required this.type,
    required this.businessName,
    required this.businessDocument,
    required this.status,
    this.description,
    this.avatarUrl,
    this.thumbnailUrl,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String userId;
  final String tenantId;
  final ProviderType type;
  final String businessName;
  final String businessDocument;
  final String status;
  final String? description;
  final String? avatarUrl;
  final String? thumbnailUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;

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

    return ProviderModel(
      id: (json['id'] ?? '').toString(),
      userId: (json['user_id'] ?? '').toString(),
      tenantId: (json['tenant_id'] ?? '').toString(),
      type: ProviderType.fromApi(json['type'] as String?),
      businessName: (json['business_name'] ?? '').toString(),
      businessDocument: (json['business_document'] ?? '').toString(),
      status: (json['status'] ?? 'under_review').toString(),
      description: nullableString(json['description']),
      avatarUrl: nullableString(json['avatar_url']),
      thumbnailUrl: nullableString(json['thumbnail_url']),
      createdAt: tryParseDate(json['created_at']),
      updatedAt: tryParseDate(json['updated_at']),
    );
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
    this.documentTypes = const [],
  });

  final String id;
  final String subcategoryId;
  final String name;
  final String? description;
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
  });

  final String id;
  final String providerId;
  final String documentTypeId;
  final String type;
  final String status;

  factory ProviderDocumentModel.fromJson(Map<String, dynamic> json) {
    return ProviderDocumentModel(
      id: (json['id'] ?? '').toString(),
      providerId: (json['provider_id'] ?? '').toString(),
      documentTypeId: (json['document_type_id'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      status: (json['status'] ?? 'pending').toString(),
    );
  }
}
