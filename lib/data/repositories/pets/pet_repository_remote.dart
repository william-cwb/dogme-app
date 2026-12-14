import '../../../utils/result.dart';
import '../../services/api/model/pet_models.dart';
import '../../services/api/pet_api_client.dart';
import '../../services/secure_storage_service.dart';
import 'pet_repository.dart';

/// Implementação remota do [PetRepository] usando Bearer token salvo.
class PetRepositoryRemote extends PetRepository {
  PetRepositoryRemote({
    required this._apiClient,
    required this._secureStorageService,
  });

  final PetApiClient _apiClient;
  final SecureStorageService _secureStorageService;

  List<PetModel> _pets = const [];
  List<SpeciesModel> _species = const [];

  @override
  List<PetModel> get pets => List.unmodifiable(_pets);

  @override
  List<SpeciesModel> get species => List.unmodifiable(_species);

  @override
  PetModel? findPetById(String petId) {
    for (final pet in _pets) {
      if (pet.id == petId) return pet;
    }
    return null;
  }

  @override
  Future<Result<List<PetModel>>> loadUserPets(String userId) async {
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    final result = await _apiClient.fetchUserPets(token, userId);
    switch (result) {
      case Ok<List<PetModel>>():
        _pets = result.value;
        notifyListeners();
        return Result.ok(pets);
      case Error<List<PetModel>>():
        return Result.error(result.error);
    }
  }

  @override
  Future<Result<PetModel>> loadPet(String petId) async {
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    final result = await _apiClient.fetchPet(token, petId);
    switch (result) {
      case Ok<PetModel>():
        _upsertPet(result.value);
        return Result.ok(result.value);
      case Error<PetModel>():
        return Result.error(result.error);
    }
  }

  @override
  Future<Result<List<SpeciesModel>>> loadSpecies({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _species.isNotEmpty) {
      return Result.ok(species);
    }

    final token = await _secureStorageService.fetchToken();
    final result = await _apiClient.fetchSpecies(token: token);
    switch (result) {
      case Ok<List<SpeciesModel>>():
        _species = result.value;
        notifyListeners();
        return Result.ok(species);
      case Error<List<SpeciesModel>>():
        return Result.error(result.error);
    }
  }

  @override
  Future<Result<List<BreedModel>>> loadBreeds({
    required String speciesId,
    String? search,
  }) async {
    final token = await _secureStorageService.fetchToken();
    return _apiClient.fetchBreeds(
      speciesId: speciesId,
      search: search,
      token: token,
    );
  }

  @override
  Future<Result<BreedModel>> loadBreedById(String breedId) async {
    final token = await _secureStorageService.fetchToken();
    return _apiClient.fetchBreedById(breedId, token: token);
  }

  @override
  Future<Result<PetModel>> createPet(CreatePetRequest request) async {
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    final result = await _apiClient.createPet(token, request);
    switch (result) {
      case Ok<PetModel>():
        _upsertPet(result.value);
        return Result.ok(result.value);
      case Error<PetModel>():
        return Result.error(result.error);
    }
  }

  @override
  Future<Result<PetModel>> updatePet(
    String petId,
    UpdatePetRequest request,
  ) async {
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    final result = await _apiClient.updatePet(token, petId, request);
    switch (result) {
      case Ok<PetModel>():
        _upsertPet(result.value);
        return Result.ok(result.value);
      case Error<PetModel>():
        return Result.error(result.error);
    }
  }

  @override
  Future<Result<PetModel>> uploadPetPhoto(
    String petId,
    PetPhotoFile photo,
  ) async {
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    final result = await _apiClient.uploadPetPhoto(token, petId, photo);
    switch (result) {
      case Ok<PetModel>():
        _upsertPet(result.value);
        return Result.ok(result.value);
      case Error<PetModel>():
        return Result.error(result.error);
    }
  }

  @override
  Future<Result<PetInvitationModel>> inviteToPet({
    required String petId,
    required String email,
  }) async {
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    return _apiClient.inviteToPet(
      token,
      petId: petId,
      email: email,
    );
  }

  @override
  Future<Result<List<PetGuestModel>>> loadPetGuests(String petId) async {
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    return _apiClient.fetchPetGuests(token, petId);
  }

  @override
  Future<Result<void>> removePetGuest({
    required String petId,
    required String userId,
  }) async {
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    return _apiClient.removePetGuest(
      token,
      petId: petId,
      userId: userId,
    );
  }

  @override
  Future<Result<List<CatalogVaccineModel>>> loadCatalogVaccines({
    String? speciesId,
  }) async {
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    return _apiClient.fetchCatalogVaccines(token, speciesId: speciesId);
  }

  @override
  Future<Result<List<PetVaccineModel>>> loadPetVaccines(String petId) async {
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    return _apiClient.fetchPetVaccines(token, petId);
  }

  @override
  Future<Result<PetVaccineModel>> createPetVaccine(
    CreatePetVaccineRequest request,
  ) async {
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    return _apiClient.createPetVaccine(token, request);
  }

  @override
  Future<Result<void>> deletePetVaccine(String vaccineId) async {
    final token = await _secureStorageService.fetchToken();
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    return _apiClient.deletePetVaccine(token, vaccineId);
  }

  void _upsertPet(PetModel pet) {
    final updated = [
      for (final existing in _pets)
        if (existing.id != pet.id) existing,
      pet,
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    _pets = updated;
    notifyListeners();
  }

  @override
  void clear() {
    _pets = const [];
    _species = const [];
    notifyListeners();
  }
}
