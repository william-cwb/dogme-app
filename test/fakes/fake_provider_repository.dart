import 'package:dogme_app/data/repositories/providers/provider_repository.dart';
import 'package:dogme_app/data/services/api/model/provider_models.dart';
import 'package:dogme_app/utils/result.dart';

class FakeProviderRepository extends ProviderRepository {
  FakeProviderRepository({
    this.createError,
    this.loadServicesError,
    this.addServiceError,
    this.uploadDocumentError,
    List<CatalogServiceOption>? catalogServices,
  }) : _catalogServices = catalogServices ?? defaultCatalogServices;

  static const List<CatalogServiceOption> defaultCatalogServices = [
    CatalogServiceOption(
      id: 'srv-walk',
      subcategoryId: 'sub-1',
      name: 'Passeio de cães',
      description: 'Passeio individual ou em grupo com monitoramento.',
      documentTypes: [
        CatalogDocumentTypeModel(
          id: 'doc-id',
          code: 'ID01',
          name: 'Documento de identidade',
          description: 'Foto legível do RG ou CNH.',
          isRequired: true,
        ),
        CatalogDocumentTypeModel(
          id: 'doc-cert',
          code: 'CR02',
          name: 'Certificado de adestramento',
          isRequired: false,
        ),
      ],
    ),
    CatalogServiceOption(
      id: 'srv-bath',
      subcategoryId: 'sub-2',
      name: 'Banho e tosa',
      description: 'Higienização completa para cães e gatos.',
      documentTypes: [
        CatalogDocumentTypeModel(
          id: 'doc-id',
          code: 'ID01',
          name: 'Documento de identidade',
          isRequired: false,
        ),
        CatalogDocumentTypeModel(
          id: 'doc-sanitary',
          code: 'AL03',
          name: 'Alvará sanitário',
          isRequired: true,
        ),
      ],
    ),
  ];

  final List<CatalogServiceOption> _catalogServices;

  String? createError;
  String? loadServicesError;
  String? addServiceError;
  String? uploadDocumentError;

  ProviderModel? _currentProvider;
  CreateProviderRequest? lastCreateRequest;
  final List<({String providerId, CreateProviderServiceRequest request})>
  addedServices = [];
  final List<
    ({String providerId, String documentTypeId, ProviderDocumentFile file})
  >
  uploadedDocuments = [];

  @override
  ProviderModel? get currentProvider => _currentProvider;

  @override
  Future<Result<List<CatalogServiceOption>>> loadCatalogServices() async {
    if (loadServicesError != null) {
      return Result.error(loadServicesError!);
    }
    return Result.ok(_catalogServices);
  }

  @override
  Future<Result<ProviderModel>> createProvider(
    CreateProviderRequest request,
  ) async {
    lastCreateRequest = request;
    if (createError != null) {
      return Result.error(createError!);
    }

    final created = ProviderModel(
      id: 'prov-created-1',
      userId: 'u1',
      tenantId: request.tenantId ?? 't1',
      type: request.type,
      businessName: request.businessName,
      businessDocument: request.businessDocument,
      description: request.description?.trim().isEmpty ?? true
          ? null
          : request.description?.trim(),
      status: 'under_review',
    );
    _currentProvider = created;
    notifyListeners();
    return Result.ok(created);
  }

  @override
  Future<Result<void>> addProviderService(
    String providerId,
    CreateProviderServiceRequest request,
  ) async {
    if (addServiceError != null) {
      return Result.error(addServiceError!);
    }
    addedServices.add((providerId: providerId, request: request));
    return const Result.ok(null);
  }

  @override
  Future<Result<ProviderDocumentModel>> uploadProviderDocument({
    required String providerId,
    required String documentTypeId,
    required ProviderDocumentFile file,
  }) async {
    if (uploadDocumentError != null) {
      return Result.error(uploadDocumentError!);
    }
    uploadedDocuments.add((
      providerId: providerId,
      documentTypeId: documentTypeId,
      file: file,
    ));
    return Result.ok(
      ProviderDocumentModel(
        id: 'pdoc-${uploadedDocuments.length}',
        providerId: providerId,
        documentTypeId: documentTypeId,
        type: 'uploaded',
        status: 'pending',
      ),
    );
  }

  @override
  void clear() {
    _currentProvider = null;
    addedServices.clear();
    uploadedDocuments.clear();
    notifyListeners();
  }
}
