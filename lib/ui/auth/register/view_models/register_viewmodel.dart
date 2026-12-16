import '../../../../data/repositories/auth/auth_repository.dart';
import '../../../../utils/command.dart';
import '../../../../utils/result.dart';

/// ViewModel de cadastro de nova conta no padrão do Compass App (`Command1`).
class RegisterViewModel {
  RegisterViewModel({required this._authRepository}) {
    register = Command1<void, RegisterFormInput>(_register);
  }

  final AuthRepository _authRepository;

  late final Command1<void, RegisterFormInput> register;

  Future<Result<void>> _register(RegisterFormInput input) {
    return _authRepository.register(
      name: input.name,
      email: input.email,
      password: input.password,
      passwordConfirmation: input.passwordConfirmation,
      phone: input.phone,
      tenantCode: input.tenantCode,
    );
  }

  void dispose() {
    register.dispose();
  }
}

class RegisterFormInput {
  const RegisterFormInput({
    required this.name,
    required this.email,
    required this.password,
    required this.passwordConfirmation,
    this.phone,
    this.tenantCode,
  });

  final String name;
  final String email;
  final String password;
  final String passwordConfirmation;
  final String? phone;
  final String? tenantCode;
}
