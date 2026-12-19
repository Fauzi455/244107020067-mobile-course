import 'dart:async';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:week15_secure_mobile/core/session_tokens.dart';
import 'package:week15_secure_mobile/data/session_vault.dart';
import 'package:week15_secure_mobile/domain/session_controller.dart';

/// Vault palsu yang bisa diatur untuk menguji setiap jalur kegagalan.
class _ScriptedVault implements SessionVault {
  _ScriptedVault({
    this.label = 'Vault uji',
    this.kind = 'memory',
    this.failRead = false,
    this.failSave = false,
    this.dropWrites = false,
  });

  @override
  final String label;

  @override
  final String kind;

  bool failRead;
  bool failSave;
  bool failClear = false;
  bool dropWrites;
  SessionTokens? stored;
  int saveCalls = 0;
  int readCalls = 0;
  int clearCalls = 0;

  @override
  Future<SessionTokens?> read() async {
    readCalls++;
    if (failRead) {
      throw StateError('baca gagal');
    }
    return stored;
  }

  @override
  Future<void> save(SessionTokens tokens) async {
    saveCalls++;
    if (failSave) {
      throw StateError('simpan gagal');
    }
    if (!dropWrites) {
      stored = tokens;
    }
  }

  @override
  Future<void> clear() async {
    clearCalls++;
    if (failClear) {
      throw StateError('hapus gagal');
    }
    stored = null;
  }
}

/// Vault yang menahan proses simpan sampai [Completer] diselesaikan.
class _GatedVault extends _ScriptedVault {
  Completer<void>? gate;

  @override
  Future<void> save(SessionTokens tokens) async {
    saveCalls++;
    final pending = gate;
    if (pending != null) {
      await pending.future;
    }
    stored = tokens;
  }
}

void main() {
  final now = DateTime(2026, 12, 18, 9, 15);

  SessionController build(SessionVault vault) =>
      SessionController(vault: vault, clock: () => now, random: Random(7));

  group('SessionController.initialize', () {
    test('vault kosong: selesai tanpa sesi dan mencatat audit info', () async {
      final vault = _ScriptedVault();
      final controller = build(vault);

      expect(controller.initialized, isFalse);
      expect(controller.hasSession, isFalse);

      await controller.initialize();

      expect(controller.initialized, isTrue);
      expect(controller.hasSession, isFalse);
      expect(controller.error, isNull);
      expect(controller.accessMasked, 'Belum ada sesi');
      expect(controller.refreshMasked, 'Belum ada sesi');
      expect(controller.issuedAtLabel, '-');
      expect(controller.audit.single.tone, AuditTone.info);
      expect(
        controller.audit.single.message,
        'Vault dibaca: belum ada sesi tersimpan',
      );

      // Pemanggilan kedua tidak membaca vault lagi.
      await controller.initialize();
      expect(vault.readCalls, 1);
    });

    test('vault berisi sesi: token dimuat dan disamarkan', () async {
      final vault = _ScriptedVault()
        ..stored = SessionTokens(
          accessToken: 'DEMO_ACCESS_SINTETIS_9F2A',
          refreshToken: 'DEMO_REFRESH_SINTETIS_71BC',
          issuedAt: now,
        );
      final controller = build(vault);

      await controller.initialize();

      expect(controller.hasSession, isTrue);
      expect(controller.accessMasked, '•••• 9F2A');
      expect(controller.refreshMasked, '•••• 71BC');
      expect(controller.issuedAtLabel, '09:15');
      expect(controller.accessExpiresLabel, '09:30');
      expect(controller.refreshExpiresLabel, '09:15');
      expect(
        controller.audit.single.message,
        'Vault dibaca: sesi ditemukan dan siap dipakai',
      );
    });

    test('vault gagal dibaca: error aman tanpa detail teknis', () async {
      final vault = _ScriptedVault(failRead: true);
      final controller = build(vault);

      await controller.initialize();

      expect(controller.initialized, isTrue);
      expect(controller.hasSession, isFalse);
      expect(controller.error, 'Gagal membaca vault dengan aman.');
      expect(controller.audit.single.tone, AuditTone.danger);
      expect(controller.error, isNot(contains('baca gagal')));
    });
  });

  group('SessionController.createDemoSession', () {
    test('menyimpan token sintetis, memverifikasi baca ulang, dan memberi label jujur', () async {
      final vault = _ScriptedVault();
      final controller = build(vault);

      await controller.initialize();
      await controller.createDemoSession();

      final stored = vault.stored!;
      expect(controller.hasSession, isTrue);
      expect(controller.error, isNull);
      expect(controller.busy, isFalse);
      expect(controller.isDeviceSecureStorage, isFalse);
      expect(controller.modeLabel, 'Demo memori sesi (web)');
      expect(stored.accessToken, startsWith('DEMO_ACCESS_'));
      expect(stored.refreshToken, startsWith('DEMO_REFRESH_'));
      expect(stored.issuedAt, now);
      expect(stored.accessTtl, const Duration(minutes: 15));
      expect(stored.refreshTtl, const Duration(days: 7));
      expect(
        controller.accessMasked,
        '•••• ${stored.accessToken.substring(stored.accessToken.length - 4)}',
      );
      expect(controller.issuedAtLabel, '09:15');
      expect(controller.accessExpiresLabel, '09:30');
      expect(controller.audit.first.tone, AuditTone.success);
      expect(
        controller.audit.first.message,
        'Sesi demo disimpan dan diverifikasi (akses 15 menit, refresh 7 hari)',
      );
      // Audit tidak boleh memuat token utuh.
      final auditText = controller.audit.map((e) => e.message).join(' ');
      expect(auditText, isNot(contains(stored.accessToken)));
      expect(auditText, isNot(contains(stored.refreshToken)));
    });

    test('vault perangkat memakai label Keystore/Keychain', () async {
      final vault = _ScriptedVault(
        label: 'Keystore / Keychain perangkat',
        kind: 'secure',
      );
      final controller = build(vault);

      await controller.initialize();
      await controller.createDemoSession();

      expect(controller.isDeviceSecureStorage, isTrue);
      expect(controller.modeLabel, 'Secure storage perangkat');
      expect(controller.storageLabel, 'Keystore / Keychain perangkat');
    });

    test(
      'gagal menyimpan: error dilaporkan dan tidak ada token di audit',
      () async {
        final vault = _ScriptedVault(failSave: true);
        final controller = build(vault);

        await controller.initialize();
        await controller.createDemoSession();

        expect(controller.hasSession, isFalse);
        expect(controller.busy, isFalse);
        expect(controller.error, 'Gagal menyimpan sesi ke vault.');
        expect(controller.audit.first.tone, AuditTone.danger);
        expect(
          controller.audit.first.message,
          'Penyimpanan sesi gagal; tidak ada token yang ditulis ke log',
        );
        expect(
          controller.audit.map((e) => e.message).join(),
          isNot(contains('DEMO_')),
        );
      },
    );

    test(
      'verifikasi baca ulang gagal bila vault mengabaikan penulisan',
      () async {
        final vault = _ScriptedVault(dropWrites: true);
        final controller = build(vault);

        await controller.initialize();
        await controller.createDemoSession();

        expect(controller.hasSession, isFalse);
        expect(controller.error, 'Gagal menyimpan sesi ke vault.');
      },
    );

    test('panggilan ganda saat sibuk diabaikan', () async {
      final vault = _GatedVault()..gate = Completer<void>();
      final controller = build(vault);
      await controller.initialize();

      final first = controller.createDemoSession();
      // Beri kesempatan fungsi async berjalan sampai titik tunggu.
      await Future<void>.delayed(Duration.zero);

      expect(controller.busy, isTrue);
      await controller.createDemoSession();
      expect(vault.saveCalls, 1);

      vault.gate!.complete();
      await first;

      expect(controller.busy, isFalse);
      expect(controller.hasSession, isTrue);
      expect(vault.saveCalls, 1);
    });
  });

  group('SessionController.rotateToken', () {
    test('tanpa sesi: rotasi dilewati dengan audit peringatan', () async {
      final vault = _ScriptedVault();
      final controller = build(vault);
      await controller.initialize();

      await controller.rotateToken();

      expect(vault.saveCalls, 0);
      expect(controller.hasSession, isFalse);
      expect(controller.audit.first.tone, AuditTone.warning);
      expect(
        controller.audit.first.message,
        'Rotasi dilewati: belum ada sesi yang bisa dirotasi',
      );
    });

    test('mengganti kedua token dan memperbarui vault', () async {
      final vault = _ScriptedVault();
      final controller = build(vault);
      await controller.initialize();
      await controller.createDemoSession();
      final before = vault.stored!;

      await controller.rotateToken();

      final after = vault.stored!;
      expect(after.accessToken, isNot(before.accessToken));
      expect(after.refreshToken, isNot(before.refreshToken));
      expect(after.accessTtl, before.accessTtl);
      expect(after.refreshTtl, before.refreshTtl);
      expect(controller.hasSession, isTrue);
      expect(controller.audit.first.tone, AuditTone.success);
      expect(
        controller.audit.first.message,
        'Token dirotasi: access dan refresh baru disimpan, yang lama diganti',
      );
    });

    test(
      'gagal rotasi: sesi lama tetap dipakai dan error dilaporkan',
      () async {
        final vault = _ScriptedVault();
        final controller = build(vault);
        await controller.initialize();
        await controller.createDemoSession();
        final before = vault.stored!;
        vault.failSave = true;

        await controller.rotateToken();

        expect(controller.tokens!.accessToken, before.accessToken);
        expect(controller.error, contains('Rotasi token gagal'));
        expect(controller.audit.first.tone, AuditTone.danger);
      },
    );
  });

  group('SessionController.logout', () {
    test('menghapus token dari vault dan mengosongkan sesi', () async {
      final vault = _ScriptedVault();
      final controller = build(vault);
      await controller.initialize();
      await controller.createDemoSession();

      await controller.logout();

      expect(vault.stored, isNull);
      expect(vault.clearCalls, 1);
      expect(controller.hasSession, isFalse);
      expect(controller.error, isNull);
      expect(controller.audit.first.tone, AuditTone.success);
      expect(
        controller.audit.first.message,
        'Logout: access dan refresh dihapus dari Vault uji',
      );
    });

    test(
      'gagal menghapus: error dilaporkan dan token tidak diklaim hilang',
      () async {
        final vault = _ScriptedVault();
        final controller = build(vault);
        await controller.initialize();
        await controller.createDemoSession();
        vault.failClear = true;

        await controller.logout();

        expect(controller.error, 'Gagal menghapus token lokal.');
        expect(controller.hasSession, isTrue);
        expect(controller.audit.first.tone, AuditTone.danger);
      },
    );
  });

  test('audit dibatasi 12 entri terbaru', () async {
    final vault = _ScriptedVault();
    final controller = build(vault);
    await controller.initialize();

    for (var i = 0; i < 15; i++) {
      await controller.rotateToken();
    }

    expect(controller.audit, hasLength(12));
    expect(controller.audit.first.tone, AuditTone.warning);
  });
}
