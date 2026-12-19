import '../core/session_tokens.dart';

/// Kontrak penyimpanan sesi. Implementasi produksi memakai secure storage;
/// implementasi memori hanya untuk demo web dan pengujian.
abstract interface class SessionVault {
  String get label;

  /// `secure` untuk Keystore/Keychain, `memory` untuk demo web/test.
  String get kind;

  Future<SessionTokens?> read();

  Future<void> save(SessionTokens tokens);

  Future<void> clear();
}

/// Vault sementara di memori untuk demo web dan test.
class MemorySessionVault implements SessionVault {
  MemorySessionVault({this.label = 'Demo web - memori sesi'});

  @override
  final String label;

  @override
  String get kind => 'memory';

  SessionTokens? _tokens;

  @override
  Future<SessionTokens?> read() async => _tokens;

  @override
  Future<void> save(SessionTokens tokens) async {
    _tokens = tokens;
  }

  @override
  Future<void> clear() async {
    _tokens = null;
  }
}
