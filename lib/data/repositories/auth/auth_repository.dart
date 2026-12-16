import 'package:flutter/foundation.dart';

import '../../../utils/result.dart';
import '../../services/api/model/auth_models.dart';
import '../../services/api/model/provider_models.dart';

/// Contrato de autenticação no padrão do Compass App (`ChangeNotifier` + `Result`).
abstract class AuthRepository extends ChangeNotifier {
  bool get isAuthenticated;
  bool get isInitialized;
  UserModel? get currentUser;
  TenantModel? get currentTenant;
  List<TenantModel> get accessibleTenants => const [];

  Future<void> loadSession();

  Future<Result<void>> login({
    required String email,
    required String password,
  });

  Future<Result<void>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    String? phone,
    String? tenantCode,
  }) async {
    return const Result.ok(null);
  }

  Future<Result<void>> logout();

  Future<Result<void>> resendVerificationEmail() async {
    return const Result.ok(null);
  }

  Future<Result<bool>> refreshVerificationStatus() async {
    return Result.ok(currentUser?.isEmailVerified ?? false);
  }

  Future<Result<String>> forgotPassword(String email) async {
    return const Result.ok('');
  }

  Future<Result<void>> updateLanguage(String lang) async {
    return const Result.ok(null);
  }

  Future<Result<UserModel>> updateProfile(UpdateProfileRequest request) async {
    final user = currentUser;
    if (user != null) {
      return Result.ok(user);
    }
    return const Result.error('Sesión no iniciada.');
  }

  Future<Result<List<TenantModel>>> loadAccessibleTenants() async {
    return Result.ok(accessibleTenants);
  }

  Future<Result<void>> switchTenant(String tenantId) async {
    return const Result.ok(null);
  }

  Future<Result<void>> joinTenantByCode(String code) async {
    return const Result.ok(null);
  }

  /// Atualiza o usuário em memória após o cadastro de fornecedor ser concluído.
  void markProviderRegistered(ProviderModel provider) {}
}
