import 'package:flutter/foundation.dart';

import '../../../data/repositories/auth/auth_repository.dart';
import '../../../data/repositories/pets/pet_repository.dart';
import '../../../data/repositories/providers/provider_repository.dart';
import '../../../data/repositories/service_requests/service_request_repository.dart';
import '../../../data/services/api/model/pet_models.dart';
import '../../../data/services/api/model/provider_models.dart';
import '../../../data/services/api/model/service_request_models.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// Opção agrupada de serviço oferecido por um fornecedor no modo busca direta.
class DirectServiceOption {
  const DirectServiceOption({
    required this.catalogServiceId,
    required this.name,
    required this.modalities,
  });

  final String catalogServiceId;
  final String name;
  final List<ServiceModality> modalities;
}

/// ViewModel de criação de solicitação de serviço (busca direta ou publicação,
/// com interruptor de urgência "preciso para hoje").
class ServiceRequestCreateViewModel extends ChangeNotifier {
  ServiceRequestCreateViewModel({
    required this._authRepository,
    required this._petRepository,
    required this._providerRepository,
    required this._serviceRequestRepository,
    this.initialUrgent = false,
    this.directProvider,
    this.directProviderId,
  }) : _hiringMode = (directProvider != null || directProviderId != null)
           ? ServiceRequestHiringMode.direct
           : ServiceRequestHiringMode.publication,
       _isUrgent = initialUrgent {
    loadInitial = Command0<void>(_loadInitial);
    submit = Command0<ServiceRequestModel>(_submit);
    addAddress = Command1<UserAddressModel, CreateUserAddressRequest>(
      _addAddress,
    );
  }

  final AuthRepository _authRepository;
  final PetRepository _petRepository;
  final ProviderRepository _providerRepository;
  final ServiceRequestRepository _serviceRequestRepository;
  final bool initialUrgent;
  final ProviderModel? directProvider;
  final String? directProviderId;

  late final Command0<void> loadInitial;
  late final Command0<ServiceRequestModel> submit;
  late final Command1<UserAddressModel, CreateUserAddressRequest> addAddress;

  ProviderModel? _provider;
  final ServiceRequestHiringMode _hiringMode;
  bool _isUrgent;
  List<PetModel> _pets = const [];
  List<CatalogServiceOption> _catalogServices = const [];
  List<UserAddressModel> _addresses = const [];

  String? _selectedPetId;
  String? _selectedCatalogServiceId;
  ServiceRequestModality? _selectedModality;
  DateTime? _scheduledAt;
  String? _selectedAddressId;
  String _description = '';

  bool get isDirect => _hiringMode == ServiceRequestHiringMode.direct;
  bool get isUrgent => _isUrgent;
  ProviderModel? get provider => _provider;
  ServiceRequestHiringMode get hiringMode => _hiringMode;

  List<PetModel> get pets => List.unmodifiable(_pets);
  List<UserAddressModel> get addresses => List.unmodifiable(_addresses);

  /// Serviços disponíveis para seleção conforme o modo de contratação.
  List<CatalogServiceOption> get availableCatalogServices {
    if (isUrgent) {
      return _catalogServices.where((s) => s.acceptsUrgency).toList();
    }
    return List.unmodifiable(_catalogServices);
  }

  /// Serviços ativos do fornecedor agrupados por `catalogServiceId` (busca direta).
  List<DirectServiceOption> get directServiceOptions {
    final p = _provider;
    if (p == null) return const [];
    final grouped = <String, ({String name, Set<ServiceModality> mods})>{};
    for (final s in p.services) {
      if (s.status != 'active') continue;
      final entry = grouped.putIfAbsent(
        s.catalogServiceId,
        () => (name: s.displayName, mods: <ServiceModality>{}),
      );
      entry.mods.add(s.modality);
    }
    return grouped.entries
        .map(
          (e) => DirectServiceOption(
            catalogServiceId: e.key,
            name: e.value.name,
            modalities: e.value.mods.toList(),
          ),
        )
        .toList();
  }

  /// Modalidades selecionáveis para o serviço atual no modo busca direta.
  List<ServiceModality> get directModalitiesForSelectedService {
    if (!isDirect || _selectedCatalogServiceId == null) return const [];
    final option = directServiceOptions
        .where((o) => o.catalogServiceId == _selectedCatalogServiceId)
        .firstOrNull;
    return option?.modalities ?? const [];
  }

  /// Na busca direta, só mostra escolha de modalidade quando o serviço tem >1 modalidade.
  bool get showDirectModalityChoice =>
      isDirect && directModalitiesForSelectedService.length > 1;

  String? get selectedPetId => _selectedPetId;
  String? get selectedCatalogServiceId => _selectedCatalogServiceId;
  ServiceRequestModality? get selectedModality => _selectedModality;
  DateTime? get scheduledAt => _scheduledAt;
  String? get selectedAddressId => _selectedAddressId;
  String get description => _description;

  bool get requiresAddress => _selectedModality?.requiresUserAddress ?? false;
  bool get requiresSchedule => !isUrgent;

  bool get canSubmit {
    if (_selectedPetId == null || _selectedPetId!.isEmpty) return false;
    if (_selectedCatalogServiceId == null ||
        _selectedCatalogServiceId!.isEmpty) {
      return false;
    }
    if (_selectedModality == null) return false;
    if (requiresSchedule && _scheduledAt == null) return false;
    if (requiresAddress &&
        (_selectedAddressId == null || _selectedAddressId!.isEmpty)) {
      return false;
    }
    if (_description.trim().length < 5) return false;
    return true;
  }

  void setUrgent(bool urgent) {
    if (_isUrgent == urgent) return;
    _isUrgent = urgent;
    if (_isUrgent) {
      _scheduledAt = null;
      if (!isDirect) {
        final allowed = availableCatalogServices;
        if (!allowed.any((s) => s.id == _selectedCatalogServiceId)) {
          _selectedCatalogServiceId =
              allowed.isNotEmpty ? allowed.first.id : null;
        }
      }
    } else {
      _scheduledAt ??= _defaultScheduleDate();
    }
    notifyListeners();
  }

  void selectPet(String petId) {
    _selectedPetId = petId;
    notifyListeners();
  }

  void selectCatalogService(String serviceId) {
    _selectedCatalogServiceId = serviceId;
    if (isDirect) {
      final mods = directModalitiesForSelectedService;
      if (mods.length == 1) {
        _selectedModality = ServiceRequestModality.fromServiceModality(
          mods.first,
        );
      } else if (mods.isNotEmpty) {
        final currentStillValid =
            _selectedModality != null &&
            mods.any(
              (m) =>
                  ServiceRequestModality.fromServiceModality(m) ==
                  _selectedModality,
            );
        if (!currentStillValid) {
          _selectedModality = ServiceRequestModality.fromServiceModality(
            mods.first,
          );
        }
      }
    }
    notifyListeners();
  }

  void selectModality(ServiceRequestModality modality) {
    _selectedModality = modality;
    if (modality.requiresUserAddress &&
        _selectedAddressId == null &&
        _addresses.isNotEmpty) {
      _selectedAddressId = _addresses.first.id;
    }
    notifyListeners();
  }

  void setScheduledAt(DateTime dateTime) {
    _scheduledAt = dateTime;
    notifyListeners();
  }

  void selectAddress(String addressId) {
    _selectedAddressId = addressId;
    notifyListeners();
  }

  void setDescription(String value) {
    _description = value;
    notifyListeners();
  }

  DateTime _defaultScheduleDate() {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 10, 0);
  }

  Future<Result<void>> _loadInitial() async {
    final userId = _authRepository.currentUser?.id;
    final providerId = directProvider?.id ?? directProviderId;

    final futures = <Future<Object>>[
      if (userId != null && userId.isNotEmpty)
        _petRepository.loadUserPets(userId)
      else
        Future.value(const Result<List<PetModel>>.ok([])),
      _serviceRequestRepository.loadUserAddresses(),
      if (isDirect)
        directProvider != null && directProvider!.services.isNotEmpty
            ? Future.value(Result<ProviderModel>.ok(directProvider!))
            : _providerRepository.fetchPublicProvider(providerId!)
      else
        _providerRepository.loadCatalogServices(),
    ];

    final results = await Future.wait<Object>(futures);

    final petsResult = results[0] as Result<List<PetModel>>;
    if (petsResult case Ok<List<PetModel>>(:final value)) {
      _pets = value;
      if (_selectedPetId == null && _pets.isNotEmpty) {
        _selectedPetId = _pets.first.id;
      }
    }

    final addrResult = results[1] as Result<List<UserAddressModel>>;
    if (addrResult case Ok<List<UserAddressModel>>(:final value)) {
      _addresses = value;
      if (_selectedAddressId == null && _addresses.isNotEmpty) {
        _selectedAddressId = _addresses.first.id;
      }
    }

    if (isDirect) {
      final provResult = results[2] as Result<ProviderModel>;
      if (provResult case Ok<ProviderModel>(:final value)) {
        _provider = value;
        final options = directServiceOptions;
        if (options.isNotEmpty) {
          selectCatalogService(options.first.catalogServiceId);
        }
      } else if (provResult case Error<ProviderModel>(:final error)) {
        notifyListeners();
        return Result.error(error);
      }
    } else {
      final catalogResult = results[2] as Result<List<CatalogServiceOption>>;
      if (catalogResult case Ok<List<CatalogServiceOption>>(:final value)) {
        _catalogServices = value;
        final allowed = availableCatalogServices;
        if (allowed.isNotEmpty) {
          _selectedCatalogServiceId = allowed.first.id;
        }
      }
      _selectedModality ??= ServiceRequestModality.atHome;
    }

    if (!isUrgent) {
      _scheduledAt ??= _defaultScheduleDate();
    }

    notifyListeners();
    return const Result.ok(null);
  }

  Future<Result<UserAddressModel>> _addAddress(
    CreateUserAddressRequest request,
  ) async {
    final result = await _serviceRequestRepository.createUserAddress(request);
    if (result case Ok<UserAddressModel>(:final value)) {
      _addresses = [value, ..._addresses];
      _selectedAddressId = value.id;
      notifyListeners();
    }
    return result;
  }

  Future<Result<ServiceRequestModel>> _submit() async {
    if (!canSubmit) {
      return const Result.error('Completa los campos obligatorios.');
    }

    final input = CreateServiceRequestInput(
      hiringMode: _hiringMode,
      isUrgent: _isUrgent,
      petId: _selectedPetId!,
      catalogServiceId: _selectedCatalogServiceId!,
      providerId: isDirect ? _provider?.id : null,
      modality: _selectedModality,
      scheduledAt: _isUrgent ? null : _scheduledAt,
      userAddressId: requiresAddress ? _selectedAddressId : null,
      description: _description.trim(),
      tenantId: _authRepository.currentTenant?.id,
    );

    return _serviceRequestRepository.createServiceRequest(input);
  }

  @override
  void dispose() {
    loadInitial.dispose();
    submit.dispose();
    addAddress.dispose();
    super.dispose();
  }
}
