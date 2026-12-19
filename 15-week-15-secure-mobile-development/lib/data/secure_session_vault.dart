import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/session_tokens.dart';
import 'session_vault.dart';

/// Menyimpan token sesi di Keystore (Android) / Keychain (iOS) melalui
/// `flutter_secure_storage`. Tidak ada fallback ke SharedPreferences.
class SecureSessionVault implements SessionVault {
  const SecureSessionVault(this._storage);

  final FlutterSecureStorage _storage;

  static const String accessKey = 'amanah.access_token';
  static const String refreshKey = 'amanah.refresh_token';
  static const String issuedAtKey = 'amanah.issued_at';
  static const String accessTtlKey = 'amanah.access_ttl_seconds';
  static const String refreshTtlKey = 'amanah.refresh_ttl_seconds';

  @override
  String get label => 'Keystore / Keychain perangkat';

  @override
  String get kind => 'secure';

  @override
  Future<SessionTokens?> read() async {
    final access = await _storage.read(key: accessKey);
    final refresh = await _storage.read(key: refreshKey);
    final issuedRaw = await _storage.read(key: issuedAtKey);
    if (access == null || refresh == null || issuedRaw == null) {
      return null;
    }
    final issuedAt = DateTime.tryParse(issuedRaw);
    if (issuedAt == null) {
      return null;
    }
    final accessSeconds = int.tryParse(
      await _storage.read(key: accessTtlKey) ?? '',
    );
    final refreshSeconds = int.tryParse(
      await _storage.read(key: refreshTtlKey) ?? '',
    );
    return SessionTokens(
      accessToken: access,
      refreshToken: refresh,
      issuedAt: issuedAt,
      accessTtl: Duration(
        seconds: accessSeconds == null || accessSeconds <= 0
            ? 900
            : accessSeconds,
      ),
      refreshTtl: Duration(
        seconds: refreshSeconds == null || refreshSeconds <= 0
            ? 604800
            : refreshSeconds,
      ),
    );
  }

  @override
  Future<void> save(SessionTokens tokens) async {
    await Future.wait<void>(<Future<void>>[
      _storage.write(key: accessKey, value: tokens.accessToken),
      _storage.write(key: refreshKey, value: tokens.refreshToken),
      _storage.write(
        key: issuedAtKey,
        value: tokens.issuedAt.toUtc().toIso8601String(),
      ),
      _storage.write(
        key: accessTtlKey,
        value: tokens.accessTtl.inSeconds.toString(),
      ),
      _storage.write(
        key: refreshTtlKey,
        value: tokens.refreshTtl.inSeconds.toString(),
      ),
    ]);
  }

  @override
  Future<void> clear() async {
    await Future.wait<void>(<Future<void>>[
      _storage.delete(key: accessKey),
      _storage.delete(key: refreshKey),
      _storage.delete(key: issuedAtKey),
      _storage.delete(key: accessTtlKey),
      _storage.delete(key: refreshTtlKey),
    ]);
  }
}
