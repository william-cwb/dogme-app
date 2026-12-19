import 'package:flutter/foundation.dart';

import '../../../../data/repositories/auth/auth_repository.dart';
import '../../../../data/repositories/pets/pet_repository.dart';
import '../../../../data/repositories/providers/provider_repository.dart';
import '../../../../data/services/api/model/banner_models.dart';
import '../../../../data/services/api/model/pet_models.dart';
import '../../../../utils/command.dart';
import '../../../../utils/result.dart';

/// ViewModel da tela de Meus Pets (padrão Compass App).
class PetsViewModel extends ChangeNotifier {
  PetsViewModel({
    required this._petRepository,
    required this._authRepository,
    this._providerRepository,
  }) {
    loadPets = Command0<void>(_loadPets);
    _petRepository.addListener(_onRepositoryChanged);
  }

  final PetRepository _petRepository;
  final AuthRepository _authRepository;
  final ProviderRepository? _providerRepository;

  late final Command0<void> loadPets;

  List<BannerModel> _banners = const [];

  List<PetModel> get pets => _petRepository.pets;
  List<BannerModel> get banners => List.unmodifiable(_banners);

  void _onRepositoryChanged() {
    notifyListeners();
  }

  Future<Result<void>> _loadPets() async {
    final userId = _authRepository.currentUser?.id;
    if (userId == null || userId.isEmpty) {
      return const Result.ok(null);
    }

    final petsFuture = _petRepository.loadUserPets(userId);
    final bannersFuture = _providerRepository?.loadBanners(
      tenantId: _authRepository.currentTenant?.id,
      placement: 'pets_top',
    );

    final result = await petsFuture;
    if (bannersFuture != null) {
      final bannersResult = await bannersFuture;
      if (bannersResult case Ok<List<BannerModel>>(:final value)) {
        _banners = value;
        notifyListeners();
      }
    }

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
