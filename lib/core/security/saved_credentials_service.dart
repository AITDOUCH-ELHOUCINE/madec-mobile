import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_madec/core/constants/storage_keys.dart';
import 'package:my_madec/core/security/secure_storage_service.dart';

class SavedLoginCredentials {
  const SavedLoginCredentials({required this.matricule});

  final String matricule;
}

/// Persists matricule only — passwords are never stored (OS autofill handles password).
class SavedCredentialsService {
  const SavedCredentialsService(this._storage);

  final SecureStorageService _storage;

  Future<SavedLoginCredentials?> load() async {
    await _purgeLegacy();
    final matricule = await _storage.read(StorageKeys.savedLoginMatricule);
    if (matricule == null || matricule.isEmpty) return null;
    return SavedLoginCredentials(matricule: matricule);
  }

  Future<void> saveMatricule(String matricule) async {
    await _storage.write(StorageKeys.savedLoginMatricule, matricule.trim());
    await _purgeLegacy();
  }

  Future<void> clear() async {
    await _storage.delete(StorageKeys.savedLoginMatricule);
    await _purgeLegacy();
  }

  Future<void> _purgeLegacy() async {
    await _storage.delete(StorageKeys.savedLoginEmail);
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
