import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Serviço de armazenamento seguro para credenciais (Keychain / Keystore).
class SecureStorageService {
  SecureStorageService({
    FlutterSecureStorage? storage,
  }) : _storage = storage ?? const FlutterSecureStorage();

  static const _tokenKey = 'dogme_auth_token';

  final FlutterSecureStorage _storage;

  Future<String?> fetchToken() {
    return _storage.read(key: _tokenKey);
  }

  Future<void> saveToken(String? token) {
    if (token == null || token.isEmpty) {
      return deleteToken();
    }
    return _storage.write(key: _tokenKey, value: token);
  }

  Future<void> deleteToken() {
    return _storage.delete(key: _tokenKey);
  }
}
