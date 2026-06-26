import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_madec/core/constants/storage_keys.dart';
import 'package:my_madec/core/security/secure_storage_service.dart';

class SavedLoginCredentials {
  const SavedLoginCredentials({required this.email});

  final String email;
}

/// Persists email only — passwords are never stored (OS autofill handles password).
class SavedCredentialsService {
  const SavedCredentialsService(this._storage);

  final SecureStorageService _storage;

  Future<SavedLoginCredentials?> load() async {
    await _purgeLegacyPassword();
    final email = await _storage.read(StorageKeys.savedLoginEmail);
    if (email == null || email.isEmpty) return null;
    return SavedLoginCredentials(email: email);
  }

  Future<void> saveEmail(String email) async {
    await _storage.write(StorageKeys.savedLoginEmail, email.trim());
    await _purgeLegacyPassword();
  }

  Future<void> clear() async {
    await _storage.delete(StorageKeys.savedLoginEmail);
    await _purgeLegacyPassword();
  }

  Future<void> _purgeLegacyPassword() async {
    await _storage.delete(StorageKeys.savedLoginPassword);
  }
}

FlutterSecureStorage createSecureStorage() {
  return const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
      resetOnError: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );
}
