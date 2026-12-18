import 'package:flutter/foundation.dart';

import '../../../../data/repositories/providers/provider_repository.dart';
import '../../../../data/services/api/model/provider_models.dart';
import '../../../../utils/command.dart';
import '../../../../utils/result.dart';

/// ViewModel de detalhes públicos de um fornecedor para o tutor.
class ProviderDetailViewModel extends ChangeNotifier {
  ProviderDetailViewModel({
    required this._providerRepository,
    required this.providerId,
    ProviderModel? initialProvider,
  }) : _provider = initialProvider {
    load = Command0<void>(_load);
    toggleFavorite = Command0<bool>(_toggleFavorite);
  }

  final ProviderRepository _providerRepository;
  final String providerId;

  late final Command0<void> load;
  late final Command0<bool> toggleFavorite;

  ProviderModel? _provider;
  ProviderModel? get provider => _provider;

  Future<Result<void>> _load() async {
    final result = await _providerRepository.fetchPublicProvider(providerId);
    switch (result) {
      case Ok<ProviderModel>(:final value):
        final override = _providerRepository.favoriteOverrideFor(providerId);
        _provider = override != null
            ? value.copyWith(isFavorited: override)
            : value;
        notifyListeners();
        return const Result.ok(null);
      case Error<ProviderModel>(:final error):
        return Result.error(error);
    }
  }

  Future<Result<bool>> _toggleFavorite() async {
    final current = _provider;
    if (current == null) return const Result.ok(false);

    final nextState = !current.isFavorited;
    _provider = current.copyWith(isFavorited: nextState);
    notifyListeners();

    final result = await _providerRepository.setProviderFavorite(
      providerId,
      isFavorited: nextState,
    );

    if (result is Error<bool>) {
      _provider = current;
      notifyListeners();
    }

    return result;
  }

  @override
  void dispose() {
    load.dispose();
    toggleFavorite.dispose();
    super.dispose();
  }
}
