import '../../../../data/repositories/auth/auth_repository.dart';
import '../../../../utils/command.dart';

class MenuViewModel {
  MenuViewModel({required this._authRepository}) {
    logout = Command0<void>(_authRepository.logout);
  }

  final AuthRepository _authRepository;

  late final Command0<void> logout;

  void dispose() {
    logout.dispose();
  }
}
