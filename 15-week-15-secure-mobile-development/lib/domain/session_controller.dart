import 'dart:math';

import 'package:flutter/foundation.dart';

import '../core/session_tokens.dart';
import '../data/session_vault.dart';

enum AuditTone { info, success, warning, danger }

class SessionAudit {
  const SessionAudit({
    required this.at,
    required this.message,
    required this.tone,
  });

  final DateTime at;
  final String message;
  final AuditTone tone;

  String get timeLabel {
    final hh = at.hour.toString().padLeft(2, '0');
    final mm = at.minute.toString().padLeft(2, '0');
    final ss = at.second.toString().padLeft(2, '0');
    return '$hh:$mm:$ss';
  }
}

/// Mengatur siklus hidup token: simpan, baca, rotasi, logout.
class SessionController extends ChangeNotifier {
  SessionController({
    required this.vault,
    DateTime Function()? clock,
    Random? random,
  }) : _clock = clock ?? DateTime.now,
       _random = random ?? Random();

  final SessionVault vault;
  final DateTime Function() _clock;
  final Random _random;
  final List<SessionAudit> _audit = <SessionAudit>[];

  SessionTokens? _tokens;
  bool _initialized = false;
  bool _busy = false;
  String? _error;

  SessionTokens? get tokens => _tokens;

  bool get hasSession => _tokens != null;

  bool get initialized => _initialized;

  bool get busy => _busy;

  String? get error => _error;

  String get storageLabel => vault.label;

  bool get isDeviceSecureStorage => vault.kind == 'secure';

  String get modeLabel => isDeviceSecureStorage
      ? 'Secure storage perangkat'
      : 'Demo memori sesi (web)';

  String get accessMasked =>
      _tokens == null ? 'Belum ada sesi' : _tokens!.maskedAccess;

  String get refreshMasked =>
      _tokens == null ? 'Belum ada sesi' : _tokens!.maskedRefresh;

  String get issuedAtLabel =>
      _tokens == null ? '-' : _formatTime(_tokens!.issuedAt);

  String get accessExpiresLabel =>
      _tokens == null ? '-' : _formatTime(_tokens!.accessExpiresAt);

  String get refreshExpiresLabel =>
      _tokens == null ? '-' : _formatTime(_tokens!.refreshExpiresAt);

  List<SessionAudit> get audit => List<SessionAudit>.unmodifiable(_audit);

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }
    try {
      _tokens = await vault.read();
      _error = null;
      _appendAudit(
        _tokens == null
            ? 'Vault dibaca: belum ada sesi tersimpan'
            : 'Vault dibaca: sesi ditemukan dan siap dipakai',
        AuditTone.info,
      );
    } catch (_) {
      _tokens = null;
      _error = 'Gagal membaca vault dengan aman.';
      _appendAudit('Gagal membaca vault; sesi tidak dimuat', AuditTone.danger);
    }
    _initialized = true;
    notifyListeners();
  }

  Future<void> createDemoSession() async {
    if (_busy) {
      return;
    }
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      final now = _clock();
      final tokens = SessionTokens(
        accessToken: _generateToken('ACCESS', now),
        refreshToken: _generateToken('REFRESH', now),
        issuedAt: now,
      );
      await vault.save(tokens);
      final stored = await vault.read();
      if (stored == null || stored.accessToken != tokens.accessToken) {
        throw StateError('Verifikasi penyimpanan gagal.');
      }
      _tokens = tokens;
      _error = null;
      _appendAudit(
        'Sesi demo disimpan dan diverifikasi (akses 15 menit, refresh 7 hari)',
        AuditTone.success,
      );
    } catch (_) {
      _error = 'Gagal menyimpan sesi ke vault.';
      _appendAudit(
        'Penyimpanan sesi gagal; tidak ada token yang ditulis ke log',
        AuditTone.danger,
      );
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> rotateToken() async {
    if (_busy) {
      return;
    }
    final current = _tokens;
    if (current == null) {
      _appendAudit(
        'Rotasi dilewati: belum ada sesi yang bisa dirotasi',
        AuditTone.warning,
      );
      notifyListeners();
      return;
    }
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      final now = _clock();
      final rotated = SessionTokens(
        accessToken: _generateToken('ACCESS', now),
        refreshToken: _generateToken('REFRESH', now),
        issuedAt: now,
        accessTtl: current.accessTtl,
        refreshTtl: current.refreshTtl,
      );
      await vault.save(rotated);
      final stored = await vault.read();
      if (stored == null || stored.refreshToken != rotated.refreshToken) {
        throw StateError('Verifikasi rotasi gagal.');
      }
      _tokens = rotated;
      _appendAudit(
        'Token dirotasi: access dan refresh baru disimpan, yang lama diganti',
        AuditTone.success,
      );
    } catch (_) {
      _error = 'Rotasi token gagal; coba logout lalu simpan ulang.';
      _appendAudit(
        'Rotasi token gagal dan tidak meninggalkan log sensitif',
        AuditTone.danger,
      );
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    if (_busy) {
      return;
    }
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      await vault.clear();
      _tokens = null;
      _appendAudit(
        'Logout: access dan refresh dihapus dari ${vault.label}',
        AuditTone.success,
      );
    } catch (_) {
      _error = 'Gagal menghapus token lokal.';
      _appendAudit('Logout gagal menghapus vault', AuditTone.danger);
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  String _generateToken(String kind, DateTime now) {
    final suffix = _random.nextInt(0xFFFFFF).toRadixString(16).padLeft(6, '0');
    return 'DEMO_${kind}_${now.millisecondsSinceEpoch}_$suffix';
  }

  String _formatTime(DateTime value) {
    final hh = value.hour.toString().padLeft(2, '0');
    final mm = value.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  void _appendAudit(String message, AuditTone tone) {
    _audit.insert(0, SessionAudit(at: _clock(), message: message, tone: tone));
    if (_audit.length > 12) {
      _audit.removeRange(12, _audit.length);
    }
  }
}
