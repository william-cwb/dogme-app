import 'package:dogme_app/data/repositories/auth/auth_repository_remote.dart';
import 'package:dogme_app/data/services/api/auth_api_client.dart';
import 'package:dogme_app/data/services/api/model/auth_models.dart';
import 'package:dogme_app/data/services/secure_storage_service.dart';
import 'package:dogme_app/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';

class _InMemorySecureStorageService extends SecureStorageService {
  String? _token;

  @override
  Future<String?> fetchToken() async => _token;

  @override
  Future<void> saveToken(String? token) async {
    _token = (token == null || token.isEmpty) ? null : token;
  }

  @override
  Future<void> deleteToken() async {
    _token = null;
  }
}

class _FakeAuthApiClient extends AuthApiClient {
  Result<LoginResponse>? loginResult;
  Result<MeResponse>? meResult;
  Result<void> logoutResult = const Result.ok(null);

  @override
  Future<Result<LoginResponse>> login(LoginRequest request) async {
    return loginResult ??
        const Result.ok(
          LoginResponse(
            token: 'sanctum-token-123',
            user: UserModel(
              id: 'u1',
              name: 'Ana Pet',
              email: 'ana@dogme.pet',
              lang: 'es_MX',
            ),
          ),
        );
  }

  @override
  Future<Result<MeResponse>> me(String token) async {
    return meResult ??
        const Result.ok(
          MeResponse(
            user: UserModel(
              id: 'u1',
              name: 'Ana Pet',
              email: 'ana@dogme.pet',
              lang: 'es_MX',
            ),
          ),
        );
  }

  @override
  Future<Result<void>> logout(String token) async => logoutResult;
}

void main() {
  test('salva token no SecureStorageService no login e remove no logout', () async {
    final storage = _InMemorySecureStorageService();
    final api = _FakeAuthApiClient();
    final repo = AuthRepositoryRemote(
      authApiClient: api,
      secureStorageService: storage,
    );

    final loginResult = await repo.login(
      email: 'ana@dogme.pet',
      password: 'secret',
    );
    expect(loginResult, isA<Ok<void>>());
    expect(repo.isAuthenticated, isTrue);
    expect(await storage.fetchToken(), 'sanctum-token-123');

    await repo.logout();
    expect(repo.isAuthenticated, isFalse);
    expect(await storage.fetchToken(), isNull);
  });

  test('loadSession restaura sessão a partir do token salvo e limpa se inválido', () async {
    final storage = _InMemorySecureStorageService();
    await storage.saveToken('saved-token');
    final api = _FakeAuthApiClient();

    final repo = AuthRepositoryRemote(
      authApiClient: api,
      secureStorageService: storage,
    );
    await repo.loadSession();

    expect(repo.isInitialized, isTrue);
    expect(repo.isAuthenticated, isTrue);
    expect(repo.currentUser?.email, 'ana@dogme.pet');

    // Simula token expirado/revogado na próxima inicialização
    final apiInvalid = _FakeAuthApiClient()
      ..meResult = const Result.error('Unauthenticated.');
    final repoInvalid = AuthRepositoryRemote(
      authApiClient: apiInvalid,
      secureStorageService: storage,
    );
    await repoInvalid.loadSession();

    expect(repoInvalid.isInitialized, isTrue);
    expect(repoInvalid.isAuthenticated, isFalse);
    expect(await storage.fetchToken(), isNull);
  });
}
