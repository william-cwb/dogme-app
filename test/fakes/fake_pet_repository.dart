import 'package:dogme_app/data/repositories/pets/pet_repository.dart';
import 'package:dogme_app/data/services/api/model/pet_models.dart';
import 'package:dogme_app/utils/result.dart';

class FakePetRepository extends PetRepository {
  FakePetRepository({
    List<PetModel>? initialPets,
    List<SpeciesModel>? species,
    Map<String, List<BreedModel>>? breedsBySpecies,
    Map<String, List<PetGuestModel>>? guestsByPet,
    Map<String, List<PetVaccineModel>>? vaccinesByPet,
    List<CatalogVaccineModel>? catalogVaccines,
    this.createError,
    this.updateError,
    this.uploadPhotoError,
    this.inviteError,
    this.removeGuestError,
  }) : _pets = List<PetModel>.from(initialPets ?? const []),
       _guestsByPet = {
         for (final entry in (guestsByPet ?? const {}).entries)
           entry.key: List<PetGuestModel>.from(entry.value),
       },
       _vaccinesByPet = {
         for (final entry in (vaccinesByPet ?? const {}).entries)
           entry.key: List<PetVaccineModel>.from(entry.value),
       },
       _catalogVaccines =
           catalogVaccines ??
           const [
             CatalogVaccineModel(
               id: 'vac-rabies',
               speciesId: 'sp-dog',
               name: 'Antirrábica',
               validityDays: 365,
             ),
             CatalogVaccineModel(
               id: 'vac-v10',
               speciesId: 'sp-dog',
               name: 'Polivalente V10',
               validityDays: 365,
             ),
           ],
       _species =
           species ??
           const [
             SpeciesModel(id: 'sp-dog', name: 'Cachorro', sortOrder: 1),
             SpeciesModel(id: 'sp-cat', name: 'Gato', sortOrder: 2),
           ],
       _breedsBySpecies =
           breedsBySpecies ??
           const {
             'sp-dog': [
               BreedModel(
                 id: 'br-golden',
                 speciesId: 'sp-dog',
                 name: 'Golden Retriever',
               ),
               BreedModel(
                 id: 'br-poodle',
                 speciesId: 'sp-dog',
                 name: 'Poodle',
               ),
             ],
             'sp-cat': [
               BreedModel(
                 id: 'br-siam',
                 speciesId: 'sp-cat',
                 name: 'Siamês',
               ),
             ],
           };

  List<PetModel> _pets;
  final Map<String, List<PetGuestModel>> _guestsByPet;
  final Map<String, List<PetVaccineModel>> _vaccinesByPet;
  final List<CatalogVaccineModel> _catalogVaccines;
  final List<SpeciesModel> _species;
  final Map<String, List<BreedModel>> _breedsBySpecies;
  int _vaccineSeq = 0;

  String? createError;
  String? updateError;
  String? uploadPhotoError;
  String? inviteError;
  String? removeGuestError;
  CreatePetRequest? lastCreateRequest;
  String? lastUpdatedPetId;
  UpdatePetRequest? lastUpdateRequest;
  String? lastUploadedPhotoPetId;
  PetPhotoFile? lastUploadedPhoto;
  String? lastInvitedPetId;
  String? lastInvitedEmail;
  String? lastRemovedGuestPetId;
  String? lastRemovedGuestUserId;
  int _invitationSeq = 0;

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
    return Result.ok(pets);
  }

  @override
  Future<Result<PetModel>> loadPet(String petId) async {
    final found = findPetById(petId);
    if (found == null) {
      return const Result.error('Pet não encontrado.');
    }
    return Result.ok(found);
  }

  @override
  Future<Result<List<SpeciesModel>>> loadSpecies({
    bool forceRefresh = false,
  }) async {
    return Result.ok(species);
  }

  @override
  Future<Result<List<BreedModel>>> loadBreeds({
    required String speciesId,
    String? search,
  }) async {
    final list = _breedsBySpecies[speciesId] ?? const [];
    return Result.ok(list);
  }

  @override
  Future<Result<BreedModel>> loadBreedById(String breedId) async {
    for (final list in _breedsBySpecies.values) {
      for (final breed in list) {
        if (breed.id == breedId) return Result.ok(breed);
      }
    }
    return const Result.error('Raça não encontrada.');
  }

  @override
  Future<Result<PetModel>> createPet(CreatePetRequest request) async {
    lastCreateRequest = request;
    if (createError != null) {
      return Result.error(createError!);
    }

    final created = PetModel(
      id: 'pet-${_pets.length + 1}',
      name: request.name,
      breedId: request.breedId,
      petSize: request.petSize,
      sex: request.sex,
      birthDate: request.birthDate,
      isNeutered: request.isNeutered,
      weightKg: request.weightKg,
      allergies: request.allergies?.trim().isEmpty ?? true
          ? null
          : request.allergies?.trim(),
      medicalConditions: request.medicalConditions?.trim().isEmpty ?? true
          ? null
          : request.medicalConditions?.trim(),
      notes: request.notes?.trim().isEmpty ?? true
          ? null
          : request.notes?.trim(),
    );
    _upsert(created);
    return Result.ok(created);
  }

  @override
  Future<Result<PetModel>> updatePet(
    String petId,
    UpdatePetRequest request,
  ) async {
    lastUpdatedPetId = petId;
    lastUpdateRequest = request;
    if (updateError != null) {
      return Result.error(updateError!);
    }

    final existing = findPetById(petId);
    final updated = PetModel(
      id: petId,
      name: request.name,
      breedId: request.breedId,
      petSize: request.petSize,
      sex: request.sex,
      birthDate: request.birthDate,
      isNeutered: request.isNeutered,
      weightKg: request.weightKg,
      photoUrl: existing?.photoUrl,
      thumbnailUrl: existing?.thumbnailUrl,
      allergies: request.allergies?.trim().isEmpty ?? true
          ? null
          : request.allergies?.trim(),
      medicalConditions: request.medicalConditions?.trim().isEmpty ?? true
          ? null
          : request.medicalConditions?.trim(),
      notes: request.notes?.trim().isEmpty ?? true
          ? null
          : request.notes?.trim(),
      updatedAt: DateTime.now().toUtc(),
    );
    _upsert(updated);
    return Result.ok(updated);
  }

  @override
  Future<Result<PetModel>> uploadPetPhoto(
    String petId,
    PetPhotoFile photo,
  ) async {
    lastUploadedPhotoPetId = petId;
    lastUploadedPhoto = photo;
    if (uploadPhotoError != null) {
      return Result.error(uploadPhotoError!);
    }

    final existing = findPetById(petId);
    if (existing == null) {
      return const Result.error('Pet não encontrado.');
    }

    final updated = PetModel(
      id: existing.id,
      name: existing.name,
      breedId: existing.breedId,
      petSize: existing.petSize,
      sex: existing.sex,
      birthDate: existing.birthDate,
      isNeutered: existing.isNeutered,
      weightKg: existing.weightKg,
      photoUrl: 'https://example.test/storage/pets/$petId/photo.jpg',
      thumbnailUrl: 'https://example.test/storage/pets/$petId/thumbnail.jpg',
      allergies: existing.allergies,
      medicalConditions: existing.medicalConditions,
      notes: existing.notes,
      updatedAt: DateTime.now().toUtc(),
    );
    _upsert(updated);
    return Result.ok(updated);
  }

  @override
  Future<Result<PetInvitationModel>> inviteToPet({
    required String petId,
    required String email,
  }) async {
    lastInvitedPetId = petId;
    lastInvitedEmail = email;
    if (inviteError != null) {
      return Result.error(inviteError!);
    }

    _invitationSeq += 1;
    return Result.ok(
      PetInvitationModel(
        id: 'inv-$_invitationSeq',
        email: email,
        type: 'pet',
        accountType: 'guest',
        status: 'pending',
        expiresAt: DateTime.utc(2026, 12, 19),
      ),
    );
  }

  @override
  Future<Result<List<PetGuestModel>>> loadPetGuests(String petId) async {
    return Result.ok(List.unmodifiable(_guestsByPet[petId] ?? const []));
  }

  @override
  Future<Result<void>> removePetGuest({
    required String petId,
    required String userId,
  }) async {
    lastRemovedGuestPetId = petId;
    lastRemovedGuestUserId = userId;
    if (removeGuestError != null) {
      return Result.error(removeGuestError!);
    }

    _guestsByPet[petId]?.removeWhere((guest) => guest.id == userId);
    return const Result.ok(null);
  }

  @override
  Future<Result<List<CatalogVaccineModel>>> loadCatalogVaccines({
    String? speciesId,
  }) async {
    if (speciesId == null || speciesId.isEmpty) {
      return Result.ok(List.unmodifiable(_catalogVaccines));
    }
    return Result.ok(
      _catalogVaccines
          .where((v) => v.speciesId == null || v.speciesId == speciesId)
          .toList(),
    );
  }

  @override
  Future<Result<List<PetVaccineModel>>> loadPetVaccines(String petId) async {
    return Result.ok(List.unmodifiable(_vaccinesByPet[petId] ?? const []));
  }

  @override
  Future<Result<PetVaccineModel>> createPetVaccine(
    CreatePetVaccineRequest request,
  ) async {
    _vaccineSeq += 1;
    final catalog = _catalogVaccines
        .where((v) => v.id == request.catalogVaccineId)
        .firstOrNull;
    final created = PetVaccineModel(
      id: 'pv-$_vaccineSeq',
      petId: request.petId,
      catalogVaccineId: request.catalogVaccineId,
      appliedDate: request.appliedDate,
      nextDoseDate: request.nextDoseDate,
      batchNumber: request.batchNumber?.trim().isEmpty ?? true
          ? null
          : request.batchNumber?.trim(),
      appliedByName: request.appliedByName?.trim().isEmpty ?? true
          ? null
          : request.appliedByName?.trim(),
      notes: request.notes?.trim().isEmpty ?? true
          ? null
          : request.notes?.trim(),
      catalogVaccine: catalog,
    );
    _vaccinesByPet.putIfAbsent(request.petId, () => []).insert(0, created);
    return Result.ok(created);
  }

  @override
  Future<Result<void>> deletePetVaccine(String vaccineId) async {
    for (final list in _vaccinesByPet.values) {
      list.removeWhere((v) => v.id == vaccineId);
    }
    return const Result.ok(null);
  }

  void _upsert(PetModel pet) {
    _pets = [
      for (final item in _pets)
        if (item.id != pet.id) item,
      pet,
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    notifyListeners();
  }

  @override
  void clear() {
    _pets = [];
    notifyListeners();
  }
}
