import '../../../../data/repositories/auth/auth_repository.dart';
import '../../../../utils/command.dart';
import '../../../../utils/result.dart';

/// ViewModel de solicitação de link de redefinição de senha (`Command1`).
class ForgotPasswordViewModel {
  ForgotPasswordViewModel({required this._authRepository}) {
    sendResetLink = Command1<String, String>(_sendResetLink);
  }

  final AuthRepository _authRepository;

  late final Command1<String, String> sendResetLink;

  Future<Result<String>> _sendResetLink(String email) {
    return _authRepository.forgotPassword(email);
  }

  void dispose() {
    sendResetLink.dispose();
  }
}
