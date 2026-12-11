import '../../../../data/repositories/auth/auth_repository.dart';
import '../../../../utils/command.dart';
import '../../../../utils/result.dart';

/// ViewModel da tela de login seguindo o padrão `Command` do Flutter Compass App.
class LoginViewModel {
  LoginViewModel({
    required this._authRepository,
  }) {
    login = Command1<void, (String email, String password)>(_login);
  }

  final AuthRepository _authRepository;

  /// Executa autenticação com `(email, password)` e expõe os estados
  /// `running`, `error`, `completed` e `result`.
  late final Command1<void, (String email, String password)> login;

  Future<Result<void>> _login((String, String) credentials) async {
    final (email, password) = credentials;
    return _authRepository.login(
      email: email.trim(),
      password: password,
    );
  }

  void dispose() {
    login.dispose();
  }
}
