import 'package:flutter/foundation.dart';

import '../../../utils/result.dart';
import '../../services/api/model/pet_models.dart';

/// Contrato do repositório de pets e catálogos de espécies/raças.
abstract class PetRepository extends ChangeNotifier {
  List<PetModel> get pets;
  List<SpeciesModel> get species;

  PetModel? findPetById(String petId);

  Future<Result<List<PetModel>>> loadUserPets(String userId);

  Future<Result<PetModel>> loadPet(String petId);

  Future<Result<List<SpeciesModel>>> loadSpecies({bool forceRefresh = false});

  Future<Result<List<BreedModel>>> loadBreeds({
    required String speciesId,
    String? search,
  });

  Future<Result<BreedModel>> loadBreedById(String breedId);

  Future<Result<PetModel>> createPet(CreatePetRequest request);

  Future<Result<PetModel>> updatePet(String petId, UpdatePetRequest request);

  Future<Result<PetModel>> uploadPetPhoto(String petId, PetPhotoFile photo);

  Future<Result<PetInvitationModel>> inviteToPet({
    required String petId,
    required String email,
  });

  Future<Result<List<PetGuestModel>>> loadPetGuests(String petId);

  Future<Result<void>> removePetGuest({
    required String petId,
    required String userId,
  });

  Future<Result<List<CatalogVaccineModel>>> loadCatalogVaccines({
    String? speciesId,
  });

  Future<Result<List<PetVaccineModel>>> loadPetVaccines(String petId);

  Future<Result<PetVaccineModel>> createPetVaccine(
    CreatePetVaccineRequest request,
  );

  Future<Result<void>> deletePetVaccine(String vaccineId);

  void clear();
}
