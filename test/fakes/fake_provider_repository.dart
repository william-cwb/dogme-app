import 'dart:typed_data';

import 'package:dogme_app/data/repositories/providers/provider_repository.dart';
import 'package:dogme_app/data/services/api/model/banner_models.dart';
import 'package:dogme_app/data/services/api/model/provider_models.dart';
import 'package:dogme_app/utils/result.dart';

class FakeProviderRepository extends ProviderRepository {
  FakeProviderRepository({
    this.createError,
    this.loadProviderError,
    this.updateError,
    this.loadServicesError,
    this.addServiceError,
    this.removeServiceError,
    this.uploadDocumentError,
    this.searchError,
    this.searchProvidersHandler,
    List<BannerModel>? initialBanners,
    List<ProviderModel>? searchableProviders,
    ProviderModel? initialProvider,
    List<CatalogServiceOption>? catalogServices,
    List<ProviderLocationModel>? initialLocations,
    List<ProviderMemberModel>? initialMembers,
    List<ProviderMemberInvitationModel>? initialMemberInvitations,
  }) : _currentProvider = initialProvider,
       _banners = List<BannerModel>.from(initialBanners ?? const []),
       _searchableProviders = List<ProviderModel>.from(
         searchableProviders ?? const [],
       ),
       _catalogServices = catalogServices ?? defaultCatalogServices,
       _locations = List<ProviderLocationModel>.from(
         initialLocations ?? const [],
       ),
       _members = List<ProviderMemberModel>.from(initialMembers ?? const []),
       _memberInvitations = List<ProviderMemberInvitationModel>.from(
         initialMemberInvitations ?? const [],
       );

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
  final List<BannerModel> _banners;
  final List<ProviderModel> _searchableProviders;
  final Map<String, bool> _favoriteOverrides = {};

  final List<ProviderSearchQuery> searchQueries = [];
  String? searchError;
  String? toggleFavoriteError;
  Future<Result<ProviderSearchPage>> Function(ProviderSearchQuery query)?
  searchProvidersHandler;

  String? createError;
  String? loadProviderError;
  String? updateError;
  String? loadServicesError;
  String? addServiceError;
  String? removeServiceError;
  String? uploadDocumentError;

  ProviderModel? _currentProvider;
  CreateProviderRequest? lastCreateRequest;
  UpdateProviderRequest? lastUpdateRequest;
  final List<({String providerId, CreateProviderServiceRequest request})>
  addedServices = [];
  final List<String> removedServiceIds = [];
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
  Future<Result<ProviderModel>> loadProvider(String providerId) async {
    if (loadProviderError != null) {
      return Result.error(loadProviderError!);
    }
    final provider =
        _currentProvider ??
        ProviderModel(
          id: providerId,
          userId: 'u1',
          tenantId: 't1',
          type: ProviderType.individual,
          businessName: 'Meu Negócio Pet',
          businessDocument: '12345678900',
          status: 'under_review',
        );
    _currentProvider = provider;
    notifyListeners();
    return Result.ok(provider);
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
  Future<Result<ProviderModel>> updateProvider(
    String providerId,
    UpdateProviderRequest request,
  ) async {
    lastUpdateRequest = request;
    if (updateError != null) {
      return Result.error(updateError!);
    }
    final current = _currentProvider;
    final updated = ProviderModel(
      id: providerId,
      userId: current?.userId ?? 'u1',
      tenantId: current?.tenantId ?? 't1',
      type: request.type,
      businessName: request.businessName,
      businessDocument: request.businessDocument,
      description: request.description?.trim().isEmpty ?? true
          ? null
          : request.description?.trim(),
      status: current?.status ?? 'under_review',
      services: current?.services ?? const [],
      documents: current?.documents ?? const [],
    );
    _currentProvider = updated;
    notifyListeners();
    return Result.ok(updated);
  }

  @override
  Future<Result<ProviderServiceModel>> addProviderService(
    String providerId,
    CreateProviderServiceRequest request,
  ) async {
    if (addServiceError != null) {
      return Result.error(addServiceError!);
    }
    addedServices.add((providerId: providerId, request: request));

    final catalogMatch = _catalogServices
        .where((s) => s.id == request.catalogServiceId)
        .firstOrNull;
    final created = ProviderServiceModel(
      id: 'ps-${addedServices.length}',
      providerId: providerId,
      catalogServiceId: request.catalogServiceId,
      modality: request.modality,
      status: 'active',
      catalogServiceName: catalogMatch?.name ?? request.catalogServiceId,
    );

    if (_currentProvider != null) {
      _currentProvider = ProviderModel(
        id: _currentProvider!.id,
        userId: _currentProvider!.userId,
        tenantId: _currentProvider!.tenantId,
        type: _currentProvider!.type,
        businessName: _currentProvider!.businessName,
        businessDocument: _currentProvider!.businessDocument,
        description: _currentProvider!.description,
        status: _currentProvider!.status,
        services: [..._currentProvider!.services, created],
        documents: _currentProvider!.documents,
      );
      notifyListeners();
    }

    return Result.ok(created);
  }

  @override
  Future<Result<void>> removeProviderService(
    String providerId,
    String serviceId,
  ) async {
    if (removeServiceError != null) {
      return Result.error(removeServiceError!);
    }
    removedServiceIds.add(serviceId);
    if (_currentProvider != null) {
      _currentProvider = ProviderModel(
        id: _currentProvider!.id,
        userId: _currentProvider!.userId,
        tenantId: _currentProvider!.tenantId,
        type: _currentProvider!.type,
        businessName: _currentProvider!.businessName,
        businessDocument: _currentProvider!.businessDocument,
        description: _currentProvider!.description,
        status: _currentProvider!.status,
        services: _currentProvider!.services
            .where((s) => s.id != serviceId)
            .toList(),
        documents: _currentProvider!.documents,
      );
      notifyListeners();
    }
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

    final created = ProviderDocumentModel(
      id: 'pdoc-${uploadedDocuments.length}',
      providerId: providerId,
      documentTypeId: documentTypeId,
      type: 'uploaded',
      status: 'pending',
    );

    if (_currentProvider != null) {
      final remaining = _currentProvider!.documents
          .where((d) => d.documentTypeId != documentTypeId)
          .toList();
      _currentProvider = ProviderModel(
        id: _currentProvider!.id,
        userId: _currentProvider!.userId,
        tenantId: _currentProvider!.tenantId,
        type: _currentProvider!.type,
        businessName: _currentProvider!.businessName,
        businessDocument: _currentProvider!.businessDocument,
        description: _currentProvider!.description,
        status: _currentProvider!.status,
        services: _currentProvider!.services,
        documents: [...remaining, created],
      );
      notifyListeners();
    }

    return Result.ok(created);
  }

  /// PNG 1x1 válido para testes de preview de imagem.
  static final Uint8List _samplePngBytes = Uint8List.fromList([
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
    0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
    0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
    0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
    0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
    0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
  ]);

  final List<String> fetchedDocumentIds = [];
  final List<ProviderLocationModel> _locations;
  final List<ProviderMemberModel> _members;
  final List<ProviderMemberInvitationModel> _memberInvitations;
  int _locationSeq = 0;
  int _memberInviteSeq = 0;

  @override
  Future<Result<List<ProviderLocationModel>>> loadProviderLocations(
    String providerId,
  ) async => Result.ok(List.unmodifiable(_locations));

  @override
  Future<Result<ProviderLocationModel>> createProviderLocation(
    String providerId,
    SaveProviderLocationRequest request,
  ) async {
    _locationSeq += 1;
    final created = ProviderLocationModel(
      id: 'loc-$_locationSeq',
      providerId: providerId,
      name: request.name,
      phone: request.phone?.isEmpty ?? true ? null : request.phone,
      status: request.status,
      isDefault: request.isDefault || _locations.isEmpty,
      serviceAllDays: request.serviceAllDays,
      street: request.street,
      number: request.number?.isEmpty ?? true ? null : request.number,
      complement: request.complement?.isEmpty ?? true
          ? null
          : request.complement,
      neighborhood: request.neighborhood?.isEmpty ?? true
          ? null
          : request.neighborhood,
      city: request.city,
      state: request.state,
      postalCode: request.postalCode,
      country: request.country,
    );
    _locations.insert(0, created);
    return Result.ok(created);
  }

  @override
  Future<Result<ProviderLocationModel>> updateProviderLocation(
    String providerId,
    String locationId,
    SaveProviderLocationRequest request,
  ) async {
    final idx = _locations.indexWhere((l) => l.id == locationId);
    if (idx < 0) return const Result.error('Location not found.');
    final updated = ProviderLocationModel(
      id: locationId,
      providerId: providerId,
      name: request.name,
      phone: request.phone?.isEmpty ?? true ? null : request.phone,
      status: request.status,
      isDefault: request.isDefault,
      serviceAllDays: request.serviceAllDays,
      street: request.street,
      number: request.number?.isEmpty ?? true ? null : request.number,
      complement: request.complement?.isEmpty ?? true
          ? null
          : request.complement,
      neighborhood: request.neighborhood?.isEmpty ?? true
          ? null
          : request.neighborhood,
      city: request.city,
      state: request.state,
      postalCode: request.postalCode,
      country: request.country,
    );
    _locations[idx] = updated;
    return Result.ok(updated);
  }

  @override
  Future<Result<void>> deleteProviderLocation(
    String providerId,
    String locationId,
  ) async {
    _locations.removeWhere((l) => l.id == locationId);
    return const Result.ok(null);
  }

  @override
  Future<Result<List<ProviderMemberModel>>> loadProviderMembers(
    String providerId,
  ) async => Result.ok(List.unmodifiable(_members));

  @override
  Future<Result<ProviderMemberModel>> updateProviderMember(
    String providerId,
    String memberId,
    UpdateProviderMemberRequest request,
  ) async {
    final idx = _members.indexWhere((m) => m.id == memberId);
    if (idx < 0) return const Result.error('Member not found.');
    final current = _members[idx];
    final updated = ProviderMemberModel(
      id: current.id,
      providerId: current.providerId,
      userId: current.userId,
      role: request.role ?? current.role,
      status: request.status ?? current.status,
      professionalLicense: request.includeProfessionalLicense
          ? (request.professionalLicense?.trim().isEmpty ?? true
                ? null
                : request.professionalLicense!.trim())
          : current.professionalLicense,
      userName: current.userName,
      userEmail: current.userEmail,
      userAvatarUrl: current.userAvatarUrl,
    );
    _members[idx] = updated;
    return Result.ok(updated);
  }

  @override
  Future<Result<ProviderMemberInvitationModel>> inviteProviderMember(
    String providerId,
    InviteProviderMemberRequest request,
  ) async {
    _memberInviteSeq += 1;
    final created = ProviderMemberInvitationModel(
      id: 'pm-inv-$_memberInviteSeq',
      token: 'tok-pm-$_memberInviteSeq',
      email: request.email,
      role: request.role,
      professionalLicense: request.professionalLicense?.isEmpty ?? true
          ? null
          : request.professionalLicense,
      status: 'pending',
      canRevoke: true,
    );
    _memberInvitations.insert(0, created);
    return Result.ok(created);
  }

  @override
  Future<Result<List<ProviderMemberInvitationModel>>>
  loadProviderMemberInvitations(
    String providerId,
  ) async => Result.ok(List.unmodifiable(_memberInvitations));

  @override
  Future<Result<void>> revokeProviderMemberInvitation(
    String invitationToken,
  ) async {
    _memberInvitations.removeWhere((inv) => inv.token == invitationToken);
    return const Result.ok(null);
  }

  @override
  Future<Result<ProviderDocumentFile>> fetchProviderDocumentFile({
    required String providerId,
    required String documentId,
  }) async {
    fetchedDocumentIds.add(documentId);
    return Result.ok(
      ProviderDocumentFile(
        bytes: _samplePngBytes,
        filename: 'document.png',
        mimeType: 'image/png',
      ),
    );
  }

  @override
  Future<Result<List<BannerModel>>> loadBanners({
    String? tenantId,
    String placement = 'explore_top',
  }) async {
    return Result.ok(
      _banners.where((b) => b.placement == placement).toList(),
    );
  }

  @override
  Future<Result<ProviderSearchPage>> searchProviders(
    ProviderSearchQuery query,
  ) async {
    searchQueries.add(query);
    if (searchProvidersHandler != null) {
      return searchProvidersHandler!(query);
    }
    if (searchError != null) {
      return Result.error(searchError!);
    }

    var filtered = _searchableProviders
        .map(
          (p) => _favoriteOverrides.containsKey(p.id)
              ? p.copyWith(isFavorited: _favoriteOverrides[p.id])
              : p,
        )
        .toList();

    if (query.favoritesOnly) {
      filtered = filtered.where((p) => p.isFavorited).toList();
    }

    final term = query.search?.trim().toLowerCase() ?? '';
    if (term.isNotEmpty) {
      filtered = filtered.where((p) {
        final nameMatch = p.businessName.toLowerCase().contains(term);
        final serviceMatch = p.services.any(
          (s) => s.displayName.toLowerCase().contains(term),
        );
        return nameMatch || serviceMatch;
      }).toList();
    }

    if (query.catalogServiceId != null && query.catalogServiceId!.isNotEmpty) {
      filtered = filtered
          .where(
            (p) => p.services.any(
              (s) => s.catalogServiceId == query.catalogServiceId,
            ),
          )
          .toList();
    }

    if (query.modality != null) {
      filtered = filtered
          .where((p) => p.services.any((s) => s.modality == query.modality))
          .toList();
    }

    if (query.providerType != null) {
      filtered = filtered.where((p) => p.type == query.providerType).toList();
    }

    if (query.minRating != null && query.minRating! > 0) {
      filtered = filtered
          .where((p) => p.averageRating >= query.minRating!)
          .toList();
    }

    if (query.urgent && query.availableOnly) {
      filtered = filtered.where((p) => p.isAvailableNow).toList();
    }

    return Result.ok(
      ProviderSearchPage(
        items: filtered,
        currentPage: query.page,
        lastPage: 1,
        total: filtered.length,
      ),
    );
  }

  @override
  Future<Result<ProviderModel>> fetchPublicProvider(String providerId) async {
    if (loadProviderError != null) {
      return Result.error(loadProviderError!);
    }
    for (final provider in _searchableProviders) {
      if (provider.id == providerId) {
        final override = _favoriteOverrides[provider.id];
        return Result.ok(
          override != null ? provider.copyWith(isFavorited: override) : provider,
        );
      }
    }
    return loadProvider(providerId);
  }

  @override
  bool? favoriteOverrideFor(String providerId) =>
      _favoriteOverrides[providerId];

  @override
  Future<Result<bool>> setProviderFavorite(
    String providerId, {
    required bool isFavorited,
  }) async {
    if (toggleFavoriteError != null) {
      return Result.error(toggleFavoriteError!);
    }
    _favoriteOverrides[providerId] = isFavorited;
    notifyListeners();
    return Result.ok(isFavorited);
  }

  @override
  void clear() {
    _currentProvider = null;
    addedServices.clear();
    removedServiceIds.clear();
    uploadedDocuments.clear();
    notifyListeners();
  }
}
