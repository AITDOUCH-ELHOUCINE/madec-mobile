import 'package:my_madec/core/constants/storage_keys.dart';
import 'package:my_madec/core/security/secure_storage_service.dart';

class JwtManager {
  JwtManager(this._secureStorage);

  final SecureStorageService _secureStorage;

  Future<String?> getAccessToken() => _secureStorage.read(StorageKeys.accessToken);
  Future<String?> getRefreshToken() => _secureStorage.read(StorageKeys.refreshToken);

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _secureStorage.write(StorageKeys.accessToken, accessToken);
    await _secureStorage.write(StorageKeys.refreshToken, refreshToken);
  }

  Future<void> clearTokens() async {
    await _secureStorage.delete(StorageKeys.accessToken);
    await _secureStorage.delete(StorageKeys.refreshToken);
  }
}

