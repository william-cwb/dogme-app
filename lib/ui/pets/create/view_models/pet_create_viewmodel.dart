import 'package:flutter/foundation.dart';

import '../../../../data/repositories/pets/pet_repository.dart';
import '../../../../data/services/api/model/pet_models.dart';
import '../../../../utils/command.dart';
import '../../../../utils/result.dart';

/// Resultado do salvamento do formulário de pet (criação ou edição + upload opcional de foto).
class PetSaveOutcome {
  const PetSaveOutcome({
    required this.pet,
    this.photoUploadError,
  });

  final PetModel pet;
  final String? photoUploadError;

  bool get hasPhotoUploadWarning =>
      photoUploadError != null && photoUploadError!.isNotEmpty;
}

/// Dados consolidados do formulário para criar ou atualizar um pet.
class PetFormPayload {
  const PetFormPayload({
    required this.name,
    required this.breedId,
    required this.petSize,
    required this.sex,
    this.birthDate,
    this.isNeutered = false,
    this.weightKg,
    this.allergies,
    this.medicalConditions,
    this.notes,
  });

  final String name;
  final String breedId;
  final PetSize petSize;
  final PetSex sex;
  final DateTime? birthDate;
  final bool isNeutered;
  final String? weightKg;
  final String? allergies;
  final String? medicalConditions;
  final String? notes;

  CreatePetRequest toCreateRequest() => CreatePetRequest(
    name: name,
    breedId: breedId,
    petSize: petSize,
    sex: sex,
    birthDate: birthDate,
    isNeutered: isNeutered,
    weightKg: weightKg,
    allergies: allergies,
    medicalConditions: medicalConditions,
    notes: notes,
  );

  UpdatePetRequest toUpdateRequest() => UpdatePetRequest(
    name: name,
    breedId: breedId,
    petSize: petSize,
    sex: sex,
    birthDate: birthDate,
    isNeutered: isNeutered,
    weightKg: weightKg,
    allergies: allergies,
    medicalConditions: medicalConditions,
    notes: notes,
  );
}

/// ViewModel do fluxo de cadastro e edição de pet (padrão Compass App).
class PetCreateViewModel extends ChangeNotifier {
  PetCreateViewModel({
    required this._petRepository,
    this.petId,
  }) {
    initialize = Command0<PetModel?>(_initialize);
    loadSpecies = Command0<void>(_loadSpecies);
    loadBreeds = Command1<void, String>(_loadBreeds);
    savePet = Command1<PetSaveOutcome, PetFormPayload>(_savePet);
  }

  final PetRepository _petRepository;

  /// Quando preenchido, o ViewModel opera em modo de edição.
  final String? petId;

  bool get isEditing => petId != null && petId!.isNotEmpty;

  late final Command0<PetModel?> initialize;
  late final Command0<void> loadSpecies;
  late final Command1<void, String> loadBreeds;
  late final Command1<PetSaveOutcome, PetFormPayload> savePet;

  PetModel? _initialPet;
  List<SpeciesModel> _species = const [];
  List<BreedModel> _breeds = const [];

  SpeciesModel? _selectedSpecies;
  BreedModel? _selectedBreed;
  PetSex? _selectedSex;
  PetSize? _selectedSize;
  DateTime? _birthDate;
  bool _isNeutered = false;
  PetPhotoFile? _selectedPhoto;

  PetModel? get initialPet => _initialPet;
  List<SpeciesModel> get species => List.unmodifiable(_species);
  List<BreedModel> get breeds => List.unmodifiable(_breeds);

  SpeciesModel? get selectedSpecies => _selectedSpecies;
  BreedModel? get selectedBreed => _selectedBreed;
  PetSex? get selectedSex => _selectedSex;
  PetSize? get selectedSize => _selectedSize;
  DateTime? get birthDate => _birthDate;
  bool get isNeutered => _isNeutered;
  PetPhotoFile? get selectedPhoto => _selectedPhoto;

  String? get existingPhotoUrl => _initialPet?.fullPhotoUrl;

  Future<Result<PetModel?>> _initialize() async {
    final speciesResult = await _loadSpecies();
    if (speciesResult is Error<void>) {
      return Result.error(speciesResult.error);
    }

    if (!isEditing) {
      return const Result.ok(null);
    }

    PetModel? pet = _petRepository.findPetById(petId!);
    if (pet == null) {
      final fetched = await _petRepository.loadPet(petId!);
      switch (fetched) {
        case Ok<PetModel>(:final value):
          pet = value;
        case Error<PetModel>(:final error):
          return Result.error(error);
      }
    }

    _initialPet = pet;
    _selectedSex = pet.sex;
    _selectedSize = pet.petSize;
    _birthDate = pet.birthDate;
    _isNeutered = pet.isNeutered;

    // Resolve raça e espécie atuais do pet
    if (pet.breedId.isNotEmpty) {
      final breedResult = await _petRepository.loadBreedById(pet.breedId);
      if (breedResult is Ok<BreedModel>) {
        final breed = breedResult.value;
        _selectedBreed = breed;
        for (final item in _species) {
          if (item.id == breed.speciesId) {
            _selectedSpecies = item;
            break;
          }
        }
        if (_selectedSpecies != null) {
          final breedsResult = await _petRepository.loadBreeds(
            speciesId: _selectedSpecies!.id,
          );
          if (breedsResult is Ok<List<BreedModel>>) {
            _breeds = breedsResult.value;
          }
        }
      }
    }

    notifyListeners();
    return Result.ok(pet);
  }

  Future<Result<void>> _loadSpecies() async {
    final result = await _petRepository.loadSpecies();
    switch (result) {
      case Ok<List<SpeciesModel>>():
        _species = result.value;
        notifyListeners();
        return const Result.ok(null);
      case Error<List<SpeciesModel>>(:final error):
        return Result.error(error);
    }
  }

  Future<Result<void>> _loadBreeds(String speciesId) async {
    final result = await _petRepository.loadBreeds(speciesId: speciesId);
    switch (result) {
      case Ok<List<BreedModel>>():
        _breeds = result.value;
        notifyListeners();
        return const Result.ok(null);
      case Error<List<BreedModel>>(:final error):
        _breeds = const [];
        notifyListeners();
        return Result.error(error);
    }
  }

  Future<Result<PetSaveOutcome>> _savePet(PetFormPayload payload) async {
    final saveResult = isEditing
        ? await _petRepository.updatePet(petId!, payload.toUpdateRequest())
        : await _petRepository.createPet(payload.toCreateRequest());

    switch (saveResult) {
      case Error<PetModel>(:final error):
        return Result.error(error);
      case Ok<PetModel>(:final value):
        var savedPet = value;
        String? photoError;

        final photo = _selectedPhoto;
        if (photo != null) {
          final uploadResult = await _petRepository.uploadPetPhoto(
            savedPet.id,
            photo,
          );
          switch (uploadResult) {
            case Ok<PetModel>(:final value):
              savedPet = value;
              _initialPet = value;
              _selectedPhoto = null;
              notifyListeners();
            case Error<PetModel>(:final error):
              photoError = error;
          }
        } else {
          _initialPet = savedPet;
        }

        return Result.ok(
          PetSaveOutcome(
            pet: savedPet,
            photoUploadError: photoError,
          ),
        );
    }
  }

  void selectSpecies(SpeciesModel species) {
    if (_selectedSpecies?.id == species.id) return;
    _selectedSpecies = species;
    _selectedBreed = null;
    _breeds = const [];
    notifyListeners();
    loadBreeds.execute(species.id);
  }

  void selectBreed(BreedModel breed) {
    if (_selectedBreed?.id == breed.id) return;
    _selectedBreed = breed;
    notifyListeners();
  }

  void selectSex(PetSex sex) {
    if (_selectedSex == sex) return;
    _selectedSex = sex;
    notifyListeners();
  }

  void selectSize(PetSize size) {
    if (_selectedSize == size) return;
    _selectedSize = size;
    notifyListeners();
  }

  void setBirthDate(DateTime? date) {
    _birthDate = date;
    notifyListeners();
  }

  void setIsNeutered(bool value) {
    if (_isNeutered == value) return;
    _isNeutered = value;
    notifyListeners();
  }

  void setSelectedPhoto(PetPhotoFile? photo) {
    _selectedPhoto = photo;
    notifyListeners();
  }

  @override
  void dispose() {
    initialize.dispose();
    loadSpecies.dispose();
    loadBreeds.dispose();
    savePet.dispose();
    super.dispose();
  }
}
