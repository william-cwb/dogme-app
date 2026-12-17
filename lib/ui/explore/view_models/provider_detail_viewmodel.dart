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
  }

  final ProviderRepository _providerRepository;
  final String providerId;

  late final Command0<void> load;

  ProviderModel? _provider;
  ProviderModel? get provider => _provider;

  Future<Result<void>> _load() async {
    final result = await _providerRepository.fetchPublicProvider(providerId);
    switch (result) {
      case Ok<ProviderModel>(:final value):
        _provider = value;
        notifyListeners();
        return const Result.ok(null);
      case Error<ProviderModel>(:final error):
        return Result.error(error);
    }
  }

  @override
  void dispose() {
    load.dispose();
    super.dispose();
  }
}
