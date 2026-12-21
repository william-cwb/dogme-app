import 'package:flutter/foundation.dart';

import '../../../data/repositories/service_requests/service_request_repository.dart';
import '../../../data/services/api/model/service_request_models.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// ViewModel da tela de listagem de solicitações do dono de pet (`/bookings`).
class ServiceRequestsViewModel extends ChangeNotifier {
  ServiceRequestsViewModel({
    required this._repository,
  }) {
    load = Command0<void>(_load);
    cancelRequest = Command1<void, String>(_cancelRequest);
    _repository.addListener(_onRepoChanged);
  }

  final ServiceRequestRepository _repository;

  late final Command0<void> load;
  late final Command1<void, String> cancelRequest;

  ServiceRequestHiringMode? _selectedMode;
  bool? _selectedUrgent;
  List<ServiceRequestModel> _requests = const [];

  ServiceRequestHiringMode? get selectedMode => _selectedMode;
  bool? get selectedUrgent => _selectedUrgent;
  List<ServiceRequestModel> get requests => List.unmodifiable(_requests);

  Future<void> selectFilter({
    ServiceRequestHiringMode? mode,
    bool? isUrgent,
  }) async {
    if (_selectedMode == mode && _selectedUrgent == isUrgent) return;
    _selectedMode = mode;
    _selectedUrgent = isUrgent;
    notifyListeners();
    await load.execute();
  }

  Future<Result<void>> _load() async {
    final result = await _repository.loadServiceRequests(
      hiringMode: _selectedMode,
      isUrgent: _selectedUrgent,
    );
    switch (result) {
      case Ok<List<ServiceRequestModel>>(:final value):
        _requests = value;
        notifyListeners();
        return const Result.ok(null);
      case Error<List<ServiceRequestModel>>(:final error):
        notifyListeners();
        return Result.error(error);
    }
  }

  Future<Result<void>> _cancelRequest(String requestId) async {
    final result = await _repository.cancelServiceRequest(requestId);
    switch (result) {
      case Ok<ServiceRequestModel>(:final value):
        _requests = _requests
            .map((r) => r.id == requestId ? value : r)
            .toList();
        notifyListeners();
        return const Result.ok(null);
      case Error<ServiceRequestModel>(:final error):
        return Result.error(error);
    }
  }

  void _onRepoChanged() {
    var repoItems = _repository.requests;
    if (_selectedMode != null) {
      repoItems = repoItems
          .where((r) => r.hiringMode == _selectedMode)
          .toList();
    }
    if (_selectedUrgent != null) {
      repoItems = repoItems
          .where((r) => r.isUrgent == _selectedUrgent)
          .toList();
    }
    _requests = repoItems;
    notifyListeners();
  }

  @override
  void dispose() {
    _repository.removeListener(_onRepoChanged);
    load.dispose();
    cancelRequest.dispose();
    super.dispose();
  }
}
