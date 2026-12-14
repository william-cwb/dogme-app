import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../../../../data/repositories/auth/auth_repository.dart';
import '../../../../data/repositories/providers/provider_repository.dart';
import '../../../../data/services/api/model/provider_models.dart';
import '../../../../utils/command.dart';
import '../../../../utils/result.dart';

/// Item consolidado de documento para gestão do fornecedor (exigido e/ou já enviado).
class ProviderDocumentItem {
  const ProviderDocumentItem({
    required this.documentTypeId,
    required this.code,
    required this.name,
    this.description,
    required this.isRequired,
    this.uploadedDocument,
  });

  final String documentTypeId;
  final String code;
  final String name;
  final String? description;
  final bool isRequired;
  final ProviderDocumentModel? uploadedDocument;

  bool get isRejected => uploadedDocument?.isRejected ?? false;
  bool get isApproved => uploadedDocument?.isApproved ?? false;
  bool get isPending => uploadedDocument?.isPending ?? false;
  bool get isMissing => uploadedDocument == null;
}

/// ViewModel da área de gestão do fornecedor (dados, serviços e documentos).
class ProviderManageViewModel extends ChangeNotifier {
  ProviderManageViewModel({
    required this._providerRepository,
    required this._authRepository,
  }) {
    loadAll = Command0<void>(_loadAll);
    updateProfile = Command1<ProviderModel, UpdateProviderRequest>(
      _updateProfile,
    );
    addService = Command1<ProviderServiceModel, CreateProviderServiceRequest>(
      _addService,
    );
    removeService = Command1<void, String>(_removeService);
    uploadDocument =
        Command1<
          ProviderDocumentModel,
          ({String documentTypeId, ProviderDocumentFile file})
        >(_uploadDocument);
  }

  final ProviderRepository _providerRepository;
  final AuthRepository _authRepository;

  late final Command0<void> loadAll;
  late final Command1<ProviderModel, UpdateProviderRequest> updateProfile;
  late final Command1<ProviderServiceModel, CreateProviderServiceRequest>
  addService;
  late final Command1<void, String> removeService;
  late final Command1<
    ProviderDocumentModel,
    ({String documentTypeId, ProviderDocumentFile file})
  >
  uploadDocument;

  ProviderModel? _provider;
  List<CatalogServiceOption> _catalogServices = const [];
  ProviderType _draftType = ProviderType.individual;

  ProviderModel? get provider => _provider;
  ProviderType get draftType => _draftType;

  List<CatalogServiceOption> get catalogServices =>
      UnmodifiableListView(_catalogServices);

  String? get _providerId =>
      _authRepository.currentUser?.providerId ?? _provider?.id;

  void setDraftType(ProviderType value) {
    if (_draftType == value) return;
    _draftType = value;
    notifyListeners();
  }

  /// Serviços ativos do catálogo que o fornecedor ainda não oferece.
  List<CatalogServiceOption> get availableCatalogServicesToAdd {
    final existingIds = (_provider?.services ?? const <ProviderServiceModel>[])
        .map((s) => s.catalogServiceId)
        .toSet();
    return _catalogServices
        .where((service) => !existingIds.contains(service.id))
        .toList();
  }

  /// Lista unificada dos documentos exigidos pelos serviços vinculados + já enviados.
  List<ProviderDocumentItem> get documentItems {
    final provider = _provider;
    if (provider == null) return const [];

    final uploadedByTypeId = <String, ProviderDocumentModel>{};
    for (final doc in provider.documents) {
      if (doc.documentTypeId.isNotEmpty) {
        uploadedByTypeId[doc.documentTypeId] = doc;
      }
    }

    final requiredById = <String, CatalogDocumentTypeModel>{};
    final offeredCatalogIds = provider.services
        .map((s) => s.catalogServiceId)
        .toSet();

    for (final catalogService in _catalogServices) {
      if (!offeredCatalogIds.contains(catalogService.id)) continue;
      for (final docType in catalogService.documentTypes) {
        final existing = requiredById[docType.id];
        if (existing == null) {
          requiredById[docType.id] = docType;
        } else if (!existing.isRequired && docType.isRequired) {
          requiredById[docType.id] = CatalogDocumentTypeModel(
            id: existing.id,
            code: existing.code,
            name: existing.name,
            description: existing.description ?? docType.description,
            isRequired: true,
          );
        }
      }
    }

    final items = <ProviderDocumentItem>[];
    final seenIds = <String>{};

    for (final docType in requiredById.values) {
      seenIds.add(docType.id);
      items.add(
        ProviderDocumentItem(
          documentTypeId: docType.id,
          code: docType.code,
          name: docType.name,
          description: docType.description,
          isRequired: docType.isRequired,
          uploadedDocument: uploadedByTypeId[docType.id],
        ),
      );
    }

    // Inclui documentos já enviados anteriormente mesmo que o serviço tenha sido alterado
    for (final uploaded in provider.documents) {
      final key = uploaded.documentTypeId.isNotEmpty
          ? uploaded.documentTypeId
          : uploaded.id;
      if (seenIds.contains(key)) continue;
      seenIds.add(key);
      items.add(
        ProviderDocumentItem(
          documentTypeId: uploaded.documentTypeId,
          code: uploaded.documentTypeCode ?? uploaded.type,
          name: uploaded.documentTypeName ?? uploaded.type,
          isRequired: false,
          uploadedDocument: uploaded,
        ),
      );
    }

    // Ordenação: rejeitados primeiro, depois faltantes obrigatórios, pendentes, aprovados
    int priority(ProviderDocumentItem item) {
      if (item.isRejected) return 0;
      if (item.isMissing && item.isRequired) return 1;
      if (item.isPending) return 2;
      if (item.isMissing) return 3;
      return 4;
    }

    items.sort((a, b) {
      final p = priority(a).compareTo(priority(b));
      if (p != 0) return p;
      return a.code.toLowerCase().compareTo(b.code.toLowerCase());
    });

    return items;
  }

  int get rejectedDocumentsCount =>
      documentItems.where((item) => item.isRejected).length;

  Future<Result<void>> _loadAll() async {
    final id = _providerId;
    if (id == null || id.isEmpty) {
      return const Result.error('Proveedor no encontrado.');
    }

    final results = await Future.wait([
      _providerRepository.loadProvider(id),
      _providerRepository.loadCatalogServices(),
    ]);

    final providerResult = results[0] as Result<ProviderModel>;
    final catalogResult = results[1] as Result<List<CatalogServiceOption>>;

    if (catalogResult is Ok<List<CatalogServiceOption>>) {
      _catalogServices = catalogResult.value;
    }

    switch (providerResult) {
      case Ok<ProviderModel>(:final value):
        _provider = value;
        _draftType = value.type;
        notifyListeners();
        return const Result.ok(null);
      case Error<ProviderModel>(:final error):
        return Result.error(error);
    }
  }

  Future<Result<ProviderModel>> _updateProfile(
    UpdateProviderRequest request,
  ) async {
    final id = _providerId;
    if (id == null || id.isEmpty) {
      return const Result.error('Proveedor no encontrado.');
    }

    final result = await _providerRepository.updateProvider(id, request);
    if (result is Ok<ProviderModel>) {
      await _refreshProviderOnly(id);
    }
    return result;
  }

  Future<Result<ProviderServiceModel>> _addService(
    CreateProviderServiceRequest request,
  ) async {
    final id = _providerId;
    if (id == null || id.isEmpty) {
      return const Result.error('Proveedor no encontrado.');
    }

    final result = await _providerRepository.addProviderService(id, request);
    if (result is Ok<ProviderServiceModel>) {
      await _refreshProviderOnly(id);
    }
    return result;
  }

  Future<Result<void>> _removeService(String serviceId) async {
    final id = _providerId;
    if (id == null || id.isEmpty) {
      return const Result.error('Proveedor no encontrado.');
    }

    final result = await _providerRepository.removeProviderService(
      id,
      serviceId,
    );
    if (result is Ok<void>) {
      await _refreshProviderOnly(id);
    }
    return result;
  }

  Future<Result<ProviderDocumentModel>> _uploadDocument(
    ({String documentTypeId, ProviderDocumentFile file}) params,
  ) async {
    final id = _providerId;
    if (id == null || id.isEmpty) {
      return const Result.error('Proveedor no encontrado.');
    }

    final result = await _providerRepository.uploadProviderDocument(
      providerId: id,
      documentTypeId: params.documentTypeId,
      file: params.file,
    );
    if (result is Ok<ProviderDocumentModel>) {
      await _refreshProviderOnly(id);
    }
    return result;
  }

  Future<Result<ProviderDocumentFile>> loadDocumentFile(
    String documentId,
  ) async {
    final id = _providerId;
    if (id == null || id.isEmpty) {
      return const Result.error('Proveedor no encontrado.');
    }

    return _providerRepository.fetchProviderDocumentFile(
      providerId: id,
      documentId: documentId,
    );
  }

  Future<void> _refreshProviderOnly(String id) async {
    final refreshed = await _providerRepository.loadProvider(id);
    if (refreshed is Ok<ProviderModel>) {
      _provider = refreshed.value;
      _draftType = refreshed.value.type;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    loadAll.dispose();
    updateProfile.dispose();
    addService.dispose();
    removeService.dispose();
    uploadDocument.dispose();
    super.dispose();
  }
}
