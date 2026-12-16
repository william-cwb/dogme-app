import '../../../utils/result.dart';
import '../../services/api/auth_api_client.dart';
import '../../services/api/model/auth_models.dart';
import '../../services/api/model/provider_models.dart';
import '../../services/secure_storage_service.dart';
import 'auth_repository.dart';

/// Implementação remota do [AuthRepository] usando Bearer token Sanctum + [SecureStorageService].
class AuthRepositoryRemote extends AuthRepository {
  AuthRepositoryRemote({
    required this._authApiClient,
    required this._secureStorageService,
  });

  final AuthApiClient _authApiClient;
  final SecureStorageService _secureStorageService;

  String? _authToken;
  UserModel? _currentUser;
  TenantModel? _currentTenant;
  List<TenantModel> _accessibleTenants = const [];
  bool _isInitialized = false;

  @override
  bool get isAuthenticated => _authToken != null && _currentUser != null;

  @override
  bool get isInitialized => _isInitialized;

  @override
  UserModel? get currentUser => _currentUser;

  @override
  TenantModel? get currentTenant => _currentTenant;

  @override
  List<TenantModel> get accessibleTenants =>
      List.unmodifiable(_accessibleTenants);

  @override
  Future<void> loadSession() async {
    if (_isInitialized) return;

    try {
      final storedToken = await _secureStorageService.fetchToken();
      if (storedToken == null || storedToken.isEmpty) {
        _clearLocalState();
        return;
      }

      final result = await _authApiClient.me(storedToken);
      switch (result) {
        case Ok<MeResponse>():
          _authToken = storedToken;
          _currentUser = result.value.user;
          _currentTenant = result.value.tenant;
        case Error<MeResponse>():
          await _secureStorageService.deleteToken();
          _clearLocalState();
      }
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  @override
  Future<Result<void>> login({
    required String email,
    required String password,
  }) async {
    final result = await _authApiClient.login(
      LoginRequest(email: email, password: password),
    );

    switch (result) {
      case Ok<LoginResponse>():
        _authToken = result.value.token;
        _currentUser = result.value.user;
        _currentTenant = result.value.tenant;
        await _secureStorageService.saveToken(result.value.token);
        notifyListeners();
        return const Result.ok(null);
      case Error<LoginResponse>():
        return Result.error(result.error);
    }
  }

  @override
  Future<Result<void>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    String? phone,
    String? tenantCode,
  }) async {
    final result = await _authApiClient.register(
      RegisterRequest(
        name: name,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
        phone: phone,
        tenantCode: tenantCode,
      ),
    );

    switch (result) {
      case Ok<LoginResponse>():
        _authToken = result.value.token;
        _currentUser = result.value.user;
        _currentTenant = result.value.tenant;
        await _secureStorageService.saveToken(result.value.token);
        if (_currentTenant == null) {
          final meResult = await _authApiClient.me(result.value.token);
          if (meResult case Ok<MeResponse>(:final value)) {
            _currentUser = value.user;
            _currentTenant = value.tenant;
          }
        }
        notifyListeners();
        return const Result.ok(null);
      case Error<LoginResponse>():
        return Result.error(result.error);
    }
  }

  @override
  Future<Result<void>> logout() async {
    final token = _authToken;
    try {
      if (token != null && token.isNotEmpty) {
        await _authApiClient.logout(token);
      }
    } finally {
      await _secureStorageService.deleteToken();
      _clearLocalState();
      notifyListeners();
    }
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> resendVerificationEmail() async {
    final token = _authToken;
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }
    return _authApiClient.resendVerificationEmail(token);
  }

  @override
  Future<Result<bool>> refreshVerificationStatus() async {
    final token = _authToken;
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    final result = await _authApiClient.me(token);
    switch (result) {
      case Ok<MeResponse>():
        _currentUser = result.value.user;
        _currentTenant = result.value.tenant;
        notifyListeners();
        return Result.ok(_currentUser?.isEmailVerified ?? false);
      case Error<MeResponse>():
        return Result.error(result.error);
    }
  }

  @override
  Future<Result<String>> forgotPassword(String email) {
    return _authApiClient.forgotPassword(email);
  }

  @override
  Future<Result<void>> updateLanguage(String lang) async {
    final token = _authToken;
    if (token == null || token.isEmpty) {
      return const Result.ok(null);
    }

    final result = await _authApiClient.updateUserLanguage(token, lang);
    switch (result) {
      case Ok<UserModel>():
        _currentUser = result.value;
        notifyListeners();
        return const Result.ok(null);
      case Error<UserModel>():
        return Result.error(result.error);
    }
  }

  @override
  Future<Result<UserModel>> updateProfile(UpdateProfileRequest request) async {
    final token = _authToken;
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    final result = await _authApiClient.updateProfile(token, request);
    switch (result) {
      case Ok<UserModel>():
        _currentUser = result.value;
        notifyListeners();
        return Result.ok(result.value);
      case Error<UserModel>():
        return Result.error(result.error);
    }
  }

  @override
  Future<Result<List<TenantModel>>> loadAccessibleTenants() async {
    final token = _authToken;
    if (token == null || token.isEmpty) {
      return const Result.ok([]);
    }

    final result = await _authApiClient.fetchAccessibleTenants(token);
    switch (result) {
      case Ok<List<TenantModel>>():
        _accessibleTenants = result.value;
        notifyListeners();
        return Result.ok(_accessibleTenants);
      case Error<List<TenantModel>>():
        return Result.error(result.error);
    }
  }

  @override
  Future<Result<void>> switchTenant(String tenantId) async {
    final token = _authToken;
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    final result = await _authApiClient.switchTenant(token, tenantId);
    switch (result) {
      case Ok<TenantModel>():
        _currentTenant = result.value;
        notifyListeners();
        return const Result.ok(null);
      case Error<TenantModel>():
        return Result.error(result.error);
    }
  }

  @override
  Future<Result<void>> joinTenantByCode(String code) async {
    final token = _authToken;
    if (token == null || token.isEmpty) {
      return const Result.error('Sesión no iniciada.');
    }

    final result = await _authApiClient.joinTenantByCode(token, code);
    switch (result) {
      case Ok<TenantModel>():
        final joined = result.value;
        _currentTenant = joined;
        final exists = _accessibleTenants.any((t) => t.id == joined.id);
        if (!exists) {
          _accessibleTenants = [..._accessibleTenants, joined];
        }
        notifyListeners();
        return const Result.ok(null);
      case Error<TenantModel>():
        return Result.error(result.error);
    }
  }

  void _clearLocalState() {
    _authToken = null;
    _currentUser = null;
    _currentTenant = null;
    _accessibleTenants = const [];
  }

  @override
  void markProviderRegistered(ProviderModel provider) {
    final user = _currentUser;
    if (user == null) return;
    _currentUser = user.copyWith(provider: provider);
    notifyListeners();
  }
}
