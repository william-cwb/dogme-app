import 'package:flutter/foundation.dart';

import '../../../../data/repositories/auth/auth_repository.dart';
import '../../../../data/repositories/pets/pet_repository.dart';
import '../../../../data/repositories/providers/provider_repository.dart';
import '../../../../data/services/api/model/auth_models.dart';
import '../../../../data/services/api/model/banner_models.dart';
import '../../../../data/services/api/model/pet_models.dart';
import '../../../../data/services/api/model/provider_models.dart';
import '../../../../utils/command.dart';
import '../../../../utils/result.dart';

/// ViewModel da aba Explorar (busca e filtragem de fornecedores no marketplace).
class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required AuthRepository authRepository,
    this._providerRepository,
    this._petRepository,
  }) : _authRepository = authRepository,
       _lastTenantId = authRepository.currentTenant?.id {
    loadInitial = Command0<void>(_loadInitial);
    search = Command0<void>(_searchFirstPage);
    loadMore = Command0<void>(_loadMore);
    logout = Command0<void>(_authRepository.logout);

    _authRepository.addListener(_onAuthChanged);
    _providerRepository?.addListener(_onProviderRepositoryChanged);
  }

  final AuthRepository _authRepository;
  final ProviderRepository? _providerRepository;
  final PetRepository? _petRepository;

  late final Command0<void> loadInitial;
  late final Command0<void> search;
  late final Command0<void> loadMore;
  late final Command0<void> logout;

  String? _lastTenantId;
  bool _initialized = false;

  List<CatalogServiceOption> _catalogServices = const [];
  List<PetModel> _userPets = const [];
  List<BannerModel> _banners = const [];
  List<BannerModel> _feedBanners = const [];
  List<ProviderModel> _providers = const [];
  int _currentPage = 1;
  int _lastPage = 1;
  int _total = 0;

  String _searchText = '';
  String? _selectedServiceId;
  ServiceModality? _selectedModality;
  ProviderType? _selectedType;
  String? _selectedPetId;
  double? _minRating;
  bool _urgentMode = false;
  bool _availableOnly = false;
  double? _latitude;
  double? _longitude;
  double? _radiusKm;
  String? _sort;
  bool _favoritesOnly = false;
  final Set<String> _togglingFavoriteIds = {};

  UserModel? get user => _authRepository.currentUser;
  TenantModel? get tenant => _authRepository.currentTenant;

  List<CatalogServiceOption> get catalogServices =>
      List.unmodifiable(_catalogServices);
  List<PetModel> get userPets => List.unmodifiable(_userPets);
  List<BannerModel> get banners => List.unmodifiable(_banners);
  List<BannerModel> get feedBanners => List.unmodifiable(_feedBanners);
  List<ProviderModel> get providers => List.unmodifiable(_providers);
  int get total => _total;
  bool get hasMore => _currentPage < _lastPage;

  String get searchText => _searchText;
  String? get selectedServiceId => _selectedServiceId;
  ServiceModality? get selectedModality => _selectedModality;
  ProviderType? get selectedType => _selectedType;
  String? get selectedPetId => _selectedPetId;
  double? get minRating => _minRating;
  bool get urgentMode => _urgentMode;
  bool get availableOnly => _availableOnly;
  double? get latitude => _latitude;
  double? get longitude => _longitude;
  double? get radiusKm => _radiusKm;
  String? get sort => _sort;
  bool get favoritesOnly => _favoritesOnly;

  bool isTogglingFavorite(String providerId) =>
      _togglingFavoriteIds.contains(providerId);

  bool get hasCoordinates => _latitude != null && _longitude != null;

  int get activeAdvancedFiltersCount {
    var count = 0;
    if (_selectedModality != null) count++;
    if (_selectedType != null) count++;
    if (_selectedPetId != null) count++;
    if (_minRating != null) count++;
    if (_selectedModality != ServiceModality.remote &&
        _radiusKm != null &&
        hasCoordinates) {
      count++;
    }
    if (_sort != null && _sort!.isNotEmpty) count++;
    return count;
  }

  bool get hasAnyFilter =>
      _searchText.trim().isNotEmpty ||
      _selectedServiceId != null ||
      _favoritesOnly ||
      _urgentMode ||
      activeAdvancedFiltersCount > 0;

  void setSearchText(String value) {
    _searchText = value;
  }

  Future<void> selectService(String? serviceId) async {
    if (_selectedServiceId == serviceId) return;
    _selectedServiceId = serviceId;
    notifyListeners();
    await search.execute();
  }

  Future<void> toggleFavoritesOnly() async {
    _favoritesOnly = !_favoritesOnly;
    notifyListeners();
    await search.execute();
  }

  Future<void> toggleUrgentMode() async {
    _urgentMode = !_urgentMode;
    if (!_urgentMode) {
      _availableOnly = false;
    }
    notifyListeners();
    await search.execute();
  }

  Future<void> toggleAvailableOnly() async {
    if (!_urgentMode) return;
    _availableOnly = !_availableOnly;
    notifyListeners();
    await search.execute();
  }

  Future<Result<bool>> toggleFavorite(ProviderModel provider) async {
    final providerRepository = _providerRepository;
    if (providerRepository == null ||
        _togglingFavoriteIds.contains(provider.id)) {
      return Result.ok(provider.isFavorited);
    }

    final nextState = !provider.isFavorited;
    _togglingFavoriteIds.add(provider.id);
    _applyLocalFavorite(provider.id, nextState);
    notifyListeners();

    final result = await providerRepository.setProviderFavorite(
      provider.id,
      isFavorited: nextState,
    );

    _togglingFavoriteIds.remove(provider.id);
    if (result is Error<bool>) {
      _applyLocalFavorite(provider.id, provider.isFavorited);
    } else if (_favoritesOnly && !nextState) {
      _providers = _providers.where((p) => p.id != provider.id).toList();
      if (_total > 0) _total--;
    }
    notifyListeners();
    return result;
  }

  void _applyLocalFavorite(String providerId, bool isFavorited) {
    _providers = _providers
        .map(
          (p) => p.id == providerId ? p.copyWith(isFavorited: isFavorited) : p,
        )
        .toList();
  }

  void _onProviderRepositoryChanged() {
    final repo = _providerRepository;
    if (repo == null || _providers.isEmpty) return;

    var changed = false;
    final updated = <ProviderModel>[];
    for (final provider in _providers) {
      final override = repo.favoriteOverrideFor(provider.id);
      if (override != null && override != provider.isFavorited) {
        changed = true;
        if (_favoritesOnly && !override) {
          if (_total > 0) _total--;
          continue;
        }
        updated.add(provider.copyWith(isFavorited: override));
      } else {
        updated.add(provider);
      }
    }

    if (changed) {
      _providers = updated;
      notifyListeners();
    }
  }

  Future<void> applyFilters({
    ServiceModality? modality,
    ProviderType? providerType,
    String? petId,
    double? minRating,
    String? sort,
    double? radiusKm,
    double? latitude,
    double? longitude,
  }) async {
    _selectedModality = modality;
    _selectedType = providerType;
    _selectedPetId = petId;
    _minRating = minRating;
    final isRemote = modality == ServiceModality.remote;
    _sort = (isRemote && sort == 'distance') ? null : sort;
    _latitude = latitude;
    _longitude = longitude;
    _radiusKm = (!isRemote && latitude != null && longitude != null)
        ? radiusKm
        : null;
    notifyListeners();
    await search.execute();
  }

  Future<void> clearFilters() async {
    _searchText = '';
    _selectedServiceId = null;
    _selectedModality = null;
    _selectedType = null;
    _selectedPetId = null;
    _minRating = null;
    _urgentMode = false;
    _availableOnly = false;
    _radiusKm = null;
    _sort = null;
    _favoritesOnly = false;
    notifyListeners();
    await search.execute();
  }

  ProviderSearchQuery _buildQuery({required int page}) {
    final isRemote = _selectedModality == ServiceModality.remote;
    return ProviderSearchQuery(
      tenantId: _authRepository.currentTenant?.id,
      search: _searchText.trim().isEmpty ? null : _searchText.trim(),
      catalogServiceId: _selectedServiceId,
      modality: _selectedModality,
      providerType: _selectedType,
      petId: _selectedPetId,
      minRating: _minRating,
      urgent: _urgentMode,
      availableOnly: _urgentMode && _availableOnly,
      latitude: isRemote ? null : _latitude,
      longitude: isRemote ? null : _longitude,
      radiusKm: isRemote ? null : _radiusKm,
      sort: (isRemote && _sort == 'distance') ? null : _sort,
      favoritesOnly: _favoritesOnly,
      page: page,
    );
  }

  Future<Result<void>> _loadInitial() async {
    final providerRepository = _providerRepository;
    if (providerRepository == null) {
      _initialized = true;
      return const Result.ok(null);
    }

    final tenantId = _authRepository.currentTenant?.id;
    final userId = _authRepository.currentUser?.id;
    final petRepo = _petRepository;
    final results = await Future.wait<Object>([
      providerRepository.loadCatalogServices(),
      providerRepository.loadBanners(
        tenantId: tenantId,
        placement: 'explore_top',
      ),
      providerRepository.loadBanners(
        tenantId: tenantId,
        placement: 'explore_feed',
      ),
      providerRepository.searchProviders(_buildQuery(page: 1)),
      if (petRepo != null && userId != null && userId.isNotEmpty)
        petRepo.loadUserPets(userId),
    ]);

    final catalogResult = results[0] as Result<List<CatalogServiceOption>>;
    final bannersResult = results[1] as Result<List<BannerModel>>;
    final feedBannersResult = results[2] as Result<List<BannerModel>>;
    final searchResult = results[3] as Result<ProviderSearchPage>;
    if (results.length > 4) {
      final petsResult = results[4] as Result<List<PetModel>>;
      if (petsResult case Ok<List<PetModel>>(:final value)) {
        _userPets = value;
      }
    }

    if (catalogResult case Ok<List<CatalogServiceOption>>(:final value)) {
      _catalogServices = value;
    }

    if (bannersResult case Ok<List<BannerModel>>(:final value)) {
      _banners = value;
    }

    if (feedBannersResult case Ok<List<BannerModel>>(:final value)) {
      _feedBanners = value;
    }

    _initialized = true;

    switch (searchResult) {
      case Ok<ProviderSearchPage>(:final value):
        _providers = value.items;
        _currentPage = value.currentPage;
        _lastPage = value.lastPage;
        _total = value.total;
        notifyListeners();
        return const Result.ok(null);
      case Error<ProviderSearchPage>(:final error):
        notifyListeners();
        return Result.error(error);
    }
  }

  Future<Result<void>> _searchFirstPage() async {
    final providerRepository = _providerRepository;
    if (providerRepository == null) return const Result.ok(null);

    final result = await providerRepository.searchProviders(
      _buildQuery(page: 1),
    );

    switch (result) {
      case Ok<ProviderSearchPage>(:final value):
        _providers = value.items;
        _currentPage = value.currentPage;
        _lastPage = value.lastPage;
        _total = value.total;
        notifyListeners();
        return const Result.ok(null);
      case Error<ProviderSearchPage>(:final error):
        notifyListeners();
        return Result.error(error);
    }
  }

  Future<Result<void>> _loadMore() async {
    final providerRepository = _providerRepository;
    if (!hasMore || providerRepository == null) return const Result.ok(null);

    final result = await providerRepository.searchProviders(
      _buildQuery(page: _currentPage + 1),
    );

    switch (result) {
      case Ok<ProviderSearchPage>(:final value):
        _providers = [..._providers, ...value.items];
        _currentPage = value.currentPage;
        _lastPage = value.lastPage;
        _total = value.total;
        notifyListeners();
        return const Result.ok(null);
      case Error<ProviderSearchPage>(:final error):
        return Result.error(error);
    }
  }

  void _onAuthChanged() {
    final nextTenantId = _authRepository.currentTenant?.id;
    if (nextTenantId != _lastTenantId) {
      _lastTenantId = nextTenantId;
      notifyListeners();
      if (_initialized && !search.running) {
        _reloadBannersForTenant(nextTenantId);
        search.execute();
      }
    }
  }

  Future<void> _reloadBannersForTenant(String? tenantId) async {
    final providerRepository = _providerRepository;
    if (providerRepository == null) return;
    final results = await Future.wait<Result<List<BannerModel>>>([
      providerRepository.loadBanners(
        tenantId: tenantId,
        placement: 'explore_top',
      ),
      providerRepository.loadBanners(
        tenantId: tenantId,
        placement: 'explore_feed',
      ),
    ]);
    if (results[0] case Ok<List<BannerModel>>(:final value)) {
      _banners = value;
    }
    if (results[1] case Ok<List<BannerModel>>(:final value)) {
      _feedBanners = value;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _authRepository.removeListener(_onAuthChanged);
    _providerRepository?.removeListener(_onProviderRepositoryChanged);
    loadInitial.dispose();
    search.dispose();
    loadMore.dispose();
    logout.dispose();
    super.dispose();
  }
}
