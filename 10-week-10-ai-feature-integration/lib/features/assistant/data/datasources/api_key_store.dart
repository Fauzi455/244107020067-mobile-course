// PENYIMPANAN API KEY (data layer).
//
// Kunci API TIDAK boleh ditulis di kode sumber. Di perangkat, kunci disimpan
// lewat `flutter_secure_storage` (Keychain/Keystore). Untuk produksi,
// sebaiknya kunci tetap berada di backend proxy agar tidak bisa diekstrak
// dari aplikasi klien.

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class ApiKeyStore {
  Future<String?> read();
  Future<void> write(String value);
  Future<void> delete();
}

class SecureApiKeyStore implements ApiKeyStore {
  SecureApiKeyStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const String storageKey = 'gemini_api_key';
  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() => _storage.read(key: storageKey);

  @override
  Future<void> write(String value) =>
      _storage.write(key: storageKey, value: value);

  @override
  Future<void> delete() => _storage.delete(key: storageKey);
}
