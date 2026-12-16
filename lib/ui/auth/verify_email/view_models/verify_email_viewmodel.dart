import '../../../../data/repositories/auth/auth_repository.dart';
import '../../../../utils/command.dart';
import '../../../../utils/result.dart';

/// ViewModel da tela de confirmação de e-mail após o cadastro (`Command0`).
class VerifyEmailViewModel {
  VerifyEmailViewModel({required this._authRepository}) {
    checkStatus = Command0<bool>(_checkStatus);
    resendEmail = Command0<void>(_resendEmail);
    logout = Command0<void>(_logout);
  }

  final AuthRepository _authRepository;

  late final Command0<bool> checkStatus;
  late final Command0<void> resendEmail;
  late final Command0<void> logout;

  String get email => _authRepository.currentUser?.email ?? '';

  Future<Result<bool>> _checkStatus() {
    return _authRepository.refreshVerificationStatus();
  }

  Future<Result<void>> _resendEmail() {
    return _authRepository.resendVerificationEmail();
  }

  Future<Result<void>> _logout() {
    return _authRepository.logout();
  }

  void dispose() {
    checkStatus.dispose();
    resendEmail.dispose();
    logout.dispose();
  }
}
