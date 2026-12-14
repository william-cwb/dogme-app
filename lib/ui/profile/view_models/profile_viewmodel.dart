import '../../../data/repositories/auth/auth_repository.dart';
import '../../../data/services/api/model/auth_models.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';
import '../../core/localization/locale_controller.dart';

/// ViewModel da tela de Perfil (logout, idioma e troca de organização via `Command`).
class ProfileViewModel {
  ProfileViewModel({
    required this._authRepository,
    required this._localeController,
  }) {
    logout = Command0<void>(_authRepository.logout);
    updateLocale = Command1<void, AppLocale>(_updateLocale);
    loadTenants = Command0<List<TenantModel>>(
      _authRepository.loadAccessibleTenants,
    );
    switchTenant = Command1<void, String>(_authRepository.switchTenant);
    joinTenant = Command1<void, String>(_authRepository.joinTenantByCode);
    updateProfile = Command1<UserModel, UpdateProfileRequest>(
      _authRepository.updateProfile,
    );
  }

  final AuthRepository _authRepository;
  final LocaleController _localeController;

  late final Command0<void> logout;
  late final Command1<void, AppLocale> updateLocale;
  late final Command0<List<TenantModel>> loadTenants;
  late final Command1<void, String> switchTenant;
  late final Command1<void, String> joinTenant;
  late final Command1<UserModel, UpdateProfileRequest> updateProfile;

  UserModel? get user => _authRepository.currentUser;
  TenantModel? get tenant => _authRepository.currentTenant;
  List<TenantModel> get accessibleTenants => _authRepository.accessibleTenants;

  Future<Result<void>> _updateLocale(AppLocale locale) async {
    _localeController.setLocale(locale);
    return _authRepository.updateLanguage(locale.code);
  }

  void dispose() {
    logout.dispose();
    updateLocale.dispose();
    loadTenants.dispose();
    switchTenant.dispose();
    joinTenant.dispose();
    updateProfile.dispose();
  }
}
