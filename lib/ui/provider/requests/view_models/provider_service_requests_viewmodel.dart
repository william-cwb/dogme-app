import 'package:flutter/foundation.dart';

import '../../../../data/repositories/auth/auth_repository.dart';
import '../../../../data/repositories/service_requests/service_request_repository.dart';
import '../../../../data/services/api/model/service_request_models.dart';
import '../../../../utils/command.dart';
import '../../../../utils/result.dart';

/// ViewModel da tela de pedidos recebidos pelo fornecedor (`/provider/requests`).
class ProviderServiceRequestsViewModel extends ChangeNotifier {
  ProviderServiceRequestsViewModel({
    required this._authRepository,
    required this._repository,
  }) {
    load = Command0<List<ServiceRequestModel>>(_load);
    _repository.addListener(_onRepoChanged);
  }

  final AuthRepository _authRepository;
  final ServiceRequestRepository _repository;

  late final Command0<List<ServiceRequestModel>> load;

  List<ServiceRequestModel> _requests = const [];
  ServiceRequestHiringMode? _selectedMode;
  bool? _selectedUrgent;

  List<ServiceRequestModel> get requests => List.unmodifiable(_requests);
  ServiceRequestHiringMode? get selectedMode => _selectedMode;
  bool? get selectedUrgent => _selectedUrgent;

  String? get providerId => _authRepository.currentUser?.provider?.id;

  void _onRepoChanged() {
    notifyListeners();
  }

  Future<Result<List<ServiceRequestModel>>> _load() async {
    final pid = providerId;
    if (pid == null || pid.isEmpty) {
      _requests = const [];
      notifyListeners();
      return const Result.ok([]);
    }

    final result = await _repository.loadProviderServiceRequests(
      providerId: pid,
      hiringMode: _selectedMode,
      isUrgent: _selectedUrgent,
    );

    if (result case Ok<List<ServiceRequestModel>>(:final value)) {
      _requests = value;
      notifyListeners();
    }
    return result;
  }

  Future<void> selectFilter({
    ServiceRequestHiringMode? mode,
    bool? isUrgent,
  }) async {
    _selectedMode = mode;
    _selectedUrgent = isUrgent;
    notifyListeners();
    await load.execute();
  }

  @override
  void dispose() {
    _repository.removeListener(_onRepoChanged);
    load.dispose();
    super.dispose();
  }
}
