import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../../../../data/repositories/auth/auth_repository.dart';
import '../../../../data/repositories/providers/provider_repository.dart';
import '../../../../data/services/api/model/provider_models.dart';
import '../../../../utils/command.dart';
import '../../../../utils/result.dart';

/// Resultado consolidado do cadastro de fornecedor com serviços e documentos.
class ProviderRegistrationOutcome {
  const ProviderRegistrationOutcome({
    required this.provider,
    this.failedServicesCount = 0,
    this.failedDocumentsCount = 0,
  });

  final ProviderModel provider;
  final int failedServicesCount;
  final int failedDocumentsCount;

  bool get hasPartialFailures =>
      failedServicesCount > 0 || failedDocumentsCount > 0;
}

/// ViewModel do fluxo guiado em 3 etapas de cadastro de fornecedor.
class ProviderRegisterViewModel extends ChangeNotifier {
  ProviderRegisterViewModel({
    required this._providerRepository,
    required this._authRepository,
  }) {
    loadCatalogServices = Command0<void>(_loadCatalogServices);
    registerProvider =
        Command1<ProviderRegistrationOutcome, CreateProviderRequest>(
          _registerProvider,
        );
  }

  final ProviderRepository _providerRepository;
  final AuthRepository _authRepository;

  late final Command0<void> loadCatalogServices;
  late final Command1<ProviderRegistrationOutcome, CreateProviderRequest>
  registerProvider;

  ProviderType _type = ProviderType.individual;
  List<CatalogServiceOption> _catalogServices = const [];
  final Map<String, ServiceModality> _selectedServices = {};
  final Map<String, ProviderDocumentFile> _selectedDocuments = {};

  ProviderType get type => _type;
  String? get activeTenantId => _authRepository.currentTenant?.id;

  List<CatalogServiceOption> get catalogServices =>
      UnmodifiableListView(_catalogServices);

  Map<String, ServiceModality> get selectedServices =>
      UnmodifiableMapView(_selectedServices);

  Map<String, ProviderDocumentFile> get selectedDocuments =>
      UnmodifiableMapView(_selectedDocuments);

  bool isServiceSelected(String catalogServiceId) =>
      _selectedServices.containsKey(catalogServiceId);

  ServiceModality modalityForService(String catalogServiceId) =>
      _selectedServices[catalogServiceId] ?? ServiceModality.atHome;

  ProviderDocumentFile? documentFileFor(String documentTypeId) =>
      _selectedDocuments[documentTypeId];

  /// União deduplicada dos documentos exigidos/opcionais pelos serviços selecionados.
  /// Se um documento é obrigatório em pelo menos um serviço selecionado, ele é obrigatório.
  List<CatalogDocumentTypeModel> get requiredDocumentsForSelectedServices {
    final byId = <String, CatalogDocumentTypeModel>{};

    for (final service in _catalogServices) {
      if (!_selectedServices.containsKey(service.id)) continue;

      for (final doc in service.documentTypes) {
        final existing = byId[doc.id];
        if (existing == null) {
          byId[doc.id] = doc;
        } else if (!existing.isRequired && doc.isRequired) {
          byId[doc.id] = CatalogDocumentTypeModel(
            id: existing.id,
            code: existing.code,
            name: existing.name,
            description: existing.description ?? doc.description,
            isRequired: true,
          );
        }
      }
    }

    final result = byId.values.toList()
      ..sort((a, b) {
        if (a.isRequired != b.isRequired) {
          return a.isRequired ? -1 : 1;
        }
        final codeCompare = a.code.toLowerCase().compareTo(
          b.code.toLowerCase(),
        );
        if (codeCompare != 0) return codeCompare;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });

    return result;
  }

  bool get hasAllRequiredDocumentsAttached {
    for (final doc in requiredDocumentsForSelectedServices) {
      if (doc.isRequired && !_selectedDocuments.containsKey(doc.id)) {
        return false;
      }
    }
    return true;
  }

  void setType(ProviderType value) {
    if (_type == value) return;
    _type = value;
    notifyListeners();
  }

  void toggleService(String catalogServiceId) {
    if (_selectedServices.containsKey(catalogServiceId)) {
      _selectedServices.remove(catalogServiceId);
    } else {
      _selectedServices[catalogServiceId] = ServiceModality.atHome;
    }
    notifyListeners();
  }

  void setServiceModality(String catalogServiceId, ServiceModality modality) {
    if (!_selectedServices.containsKey(catalogServiceId)) return;
    if (_selectedServices[catalogServiceId] == modality) return;
    _selectedServices[catalogServiceId] = modality;
    notifyListeners();
  }

  void setDocumentFile(String documentTypeId, ProviderDocumentFile file) {
    _selectedDocuments[documentTypeId] = file;
    notifyListeners();
  }

  void removeDocumentFile(String documentTypeId) {
    if (_selectedDocuments.remove(documentTypeId) != null) {
      notifyListeners();
    }
  }

  Future<Result<void>> _loadCatalogServices() async {
    final result = await _providerRepository.loadCatalogServices();
    switch (result) {
      case Ok(:final value):
        _catalogServices = value;
        notifyListeners();
        return const Result.ok(null);
      case Error(:final error):
        return Result.error(error);
    }
  }

  Future<Result<ProviderRegistrationOutcome>> _registerProvider(
    CreateProviderRequest request,
  ) async {
    final createResult = await _providerRepository.createProvider(request);
    switch (createResult) {
      case Error(:final error):
        return Result.error(error);
      case Ok(:final value):
        final provider = value;
        _authRepository.markProviderRegistered(provider.id);

        var failedServices = 0;
        for (final entry in _selectedServices.entries) {
          final serviceResult = await _providerRepository.addProviderService(
            provider.id,
            CreateProviderServiceRequest(
              catalogServiceId: entry.key,
              modality: entry.value,
            ),
          );
          if (serviceResult is Error) {
            failedServices++;
          }
        }

        var failedDocuments = 0;
        final applicableDocs = requiredDocumentsForSelectedServices;
        for (final doc in applicableDocs) {
          final file = _selectedDocuments[doc.id];
          if (file == null) continue;

          final uploadResult = await _providerRepository.uploadProviderDocument(
            providerId: provider.id,
            documentTypeId: doc.id,
            file: file,
          );
          if (uploadResult is Error) {
            failedDocuments++;
          }
        }

        return Result.ok(
          ProviderRegistrationOutcome(
            provider: provider,
            failedServicesCount: failedServices,
            failedDocumentsCount: failedDocuments,
          ),
        );
    }
  }

  @override
  void dispose() {
    loadCatalogServices.dispose();
    registerProvider.dispose();
    super.dispose();
  }
}
