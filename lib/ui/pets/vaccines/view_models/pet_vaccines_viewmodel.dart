import 'package:flutter/foundation.dart';

import '../../../../data/repositories/pets/pet_repository.dart';
import '../../../../data/services/api/model/pet_models.dart';
import '../../../../utils/command.dart';
import '../../../../utils/result.dart';

/// ViewModel da carteira de vacinas de um pet (padrão Compass App).
class PetVaccinesViewModel extends ChangeNotifier {
  PetVaccinesViewModel({
    required this._petRepository,
    required this.petId,
  }) {
    loadAll = Command0<void>(_loadAll);
    addVaccine = Command1<PetVaccineModel, CreatePetVaccineRequest>(
      _addVaccine,
    );
    deleteVaccine = Command1<void, String>(_deleteVaccine);
    _pet = _petRepository.findPetById(petId);
  }

  final PetRepository _petRepository;
  final String petId;

  late final Command0<void> loadAll;
  late final Command1<PetVaccineModel, CreatePetVaccineRequest> addVaccine;
  late final Command1<void, String> deleteVaccine;

  PetModel? _pet;
  List<PetVaccineModel> _vaccines = const [];
  List<CatalogVaccineModel> _catalogVaccines = const [];
  String? _deletingId;

  PetModel? get pet => _pet;
  bool get isOwner => _pet?.isOwner ?? true;
  List<PetVaccineModel> get vaccines => List.unmodifiable(_vaccines);
  List<CatalogVaccineModel> get catalogVaccines =>
      List.unmodifiable(_catalogVaccines);
  String? get deletingId => _deletingId;

  Future<Result<void>> _loadAll() async {
    if (_pet == null) {
      final petResult = await _petRepository.loadPet(petId);
      if (petResult case Ok<PetModel>(:final value)) {
        _pet = value;
      }
    }

    String? speciesId;
    if (_pet != null && _pet!.breedId.isNotEmpty) {
      final breedResult = await _petRepository.loadBreedById(_pet!.breedId);
      if (breedResult case Ok<BreedModel>(:final value)) {
        speciesId = value.speciesId;
      }
    }

    final vaccinesResult = await _petRepository.loadPetVaccines(petId);
    final catalogResult = await _petRepository.loadCatalogVaccines(
      speciesId: speciesId,
    );

    if (catalogResult case Ok<List<CatalogVaccineModel>>(:final value)) {
      _catalogVaccines = value;
    }

    switch (vaccinesResult) {
      case Ok<List<PetVaccineModel>>(:final value):
        _vaccines = value;
        notifyListeners();
        return const Result.ok(null);
      case Error<List<PetVaccineModel>>(:final error):
        notifyListeners();
        return Result.error(error);
    }
  }

  Future<Result<PetVaccineModel>> _addVaccine(
    CreatePetVaccineRequest request,
  ) async {
    final result = await _petRepository.createPetVaccine(request);
    switch (result) {
      case Ok<PetVaccineModel>(:final value):
        _vaccines = [value, ..._vaccines];
        notifyListeners();
        return Result.ok(value);
      case Error<PetVaccineModel>(:final error):
        return Result.error(error);
    }
  }

  Future<Result<void>> _deleteVaccine(String vaccineId) async {
    _deletingId = vaccineId;
    notifyListeners();
    try {
      final result = await _petRepository.deletePetVaccine(vaccineId);
      switch (result) {
        case Ok<void>():
          _vaccines = _vaccines.where((v) => v.id != vaccineId).toList();
          notifyListeners();
          return const Result.ok(null);
        case Error<void>(:final error):
          return Result.error(error);
      }
    } finally {
      _deletingId = null;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    loadAll.dispose();
    addVaccine.dispose();
    deleteVaccine.dispose();
    super.dispose();
  }
}
