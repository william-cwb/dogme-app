import 'package:flutter/foundation.dart';

import '../../../../data/repositories/auth/auth_repository.dart';
import '../../../../data/repositories/pets/pet_repository.dart';
import '../../../../data/services/api/model/pet_models.dart';
import '../../../../utils/command.dart';
import '../../../../utils/result.dart';

/// ViewModel da tela de Meus Pets (padrão Compass App).
class PetsViewModel extends ChangeNotifier {
  PetsViewModel({
    required this._petRepository,
    required this._authRepository,
  }) {
    loadPets = Command0<void>(_loadPets);
    _petRepository.addListener(_onRepositoryChanged);
  }

  final PetRepository _petRepository;
  final AuthRepository _authRepository;

  late final Command0<void> loadPets;

  List<PetModel> get pets => _petRepository.pets;

  void _onRepositoryChanged() {
    notifyListeners();
  }

  Future<Result<void>> _loadPets() async {
    final userId = _authRepository.currentUser?.id;
    if (userId == null || userId.isEmpty) {
      return const Result.ok(null);
    }

    final result = await _petRepository.loadUserPets(userId);
    return switch (result) {
      Ok<List<PetModel>>() => const Result.ok(null),
      Error<List<PetModel>>(:final error) => Result.error(error),
    };
  }

  @override
  void dispose() {
    _petRepository.removeListener(_onRepositoryChanged);
    loadPets.dispose();
    super.dispose();
  }
}
