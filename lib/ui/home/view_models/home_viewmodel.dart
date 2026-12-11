import '../../../../data/repositories/auth/auth_repository.dart';
import '../../../../data/services/api/model/auth_models.dart';
import '../../../../utils/command.dart';

class HomeViewModel {
  HomeViewModel({
    required this._authRepository,
  }) {
    logout = Command0<void>(_authRepository.logout);
  }

  final AuthRepository _authRepository;

  late final Command0<void> logout;

  UserModel? get user => _authRepository.currentUser;
  TenantModel? get tenant => _authRepository.currentTenant;

  void dispose() {
    logout.dispose();
  }
}
