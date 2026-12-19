import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:week15_secure_mobile/app.dart';
import 'package:week15_secure_mobile/core/app_config.dart';
import 'package:week15_secure_mobile/core/screen_guard.dart';
import 'package:week15_secure_mobile/core/session_tokens.dart';
import 'package:week15_secure_mobile/data/secure_session_vault.dart';
import 'package:week15_secure_mobile/data/session_vault.dart';

class _FakeGuard implements ScreenGuard {
  _FakeGuard({this.supported = true});

  final bool supported;
  int enableCalls = 0;
  int disableCalls = 0;

  @override
  String get label => 'FLAG_SECURE (uji)';

  @override
  bool get isSupported => supported;

  @override
  Future<void> enable() async {
    enableCalls++;
  }

  @override
  Future<void> disable() async {
    disableCalls++;
  }
}

class _BrokenVault implements SessionVault {
  @override
  String get label => 'Vault rusak';

  @override
  String get kind => 'memory';

  @override
  Future<SessionTokens?> read() async => throw StateError('rusak');

  @override
  Future<void> save(SessionTokens tokens) async => throw StateError('rusak');

  @override
  Future<void> clear() async => throw StateError('rusak');
}

const _config = 'https://api.example.test';

Widget _buildApp({SessionVault? vault, ScreenGuard? guard, AppConfig? config}) {
  return AmanahApp(
    vault: vault ?? MemorySessionVault(),
    screenGuard: guard ?? _FakeGuard(),
    config:
        config ?? AppConfig.validate(apiBaseUrl: _config, environment: 'uji'),
    clock: () => DateTime(2026, 12, 18, 9, 15),
    random: Random(42),
  );
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'Beranda menampilkan identitas, matriks OWASP, dan label mode web',
    (tester) async {
      final guard = _FakeGuard();
      await tester.pumpWidget(_buildApp(guard: guard));
      await tester.pumpAndSettle();

      expect(find.text('AMANAH'), findsOneWidget);
      expect(find.text('Vault pribadi mahasiswa'), findsOneWidget);
      expect(find.text('v1.0.0+1'), findsOneWidget);
      expect(find.text('UJI'), findsOneWidget);
      expect(find.text('Mode demo web yang jujur'), findsOneWidget);
      expect(find.text('Ringkasan kontrol lokal'), findsOneWidget);
      expect(find.text('Kontrol OWASP Mobile Top 10'), findsOneWidget);
      for (var i = 1; i <= 10; i++) {
        expect(find.text('M$i'), findsOneWidget);
      }
      expect(find.text('Risiko yang diterima'), findsOneWidget);
      expect(find.text('R1'), findsOneWidget);
      expect(find.text('R3'), findsOneWidget);
      expect(find.text('Batas bukti'), findsOneWidget);
      expect(guard.enableCalls, 0);
      expect(guard.disableCalls, 0);
    },
  );

  testWidgets(
    'Sesi memakai vault memori: simpan, rotasi, logout, lalu lepas proteksi layar',
    (tester) async {
      final guard = _FakeGuard();
      final vault = MemorySessionVault();
      await tester.pumpWidget(_buildApp(vault: vault, guard: guard));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('nav-session')));
      await tester.pumpAndSettle();

      expect(find.text('Sesi aman'), findsOneWidget);
      expect(find.text('DEMO WEB'), findsOneWidget);
      expect(find.text('Demo web - memori sesi'), findsOneWidget);
      expect(find.text('Belum ada sesi demo'), findsOneWidget);
      expect(find.text('Proteksi layar - FLAG_SECURE (uji)'), findsOneWidget);
      expect(find.text('AKTIF'), findsOneWidget);
      expect(guard.enableCalls, 1);

      await _tapVisible(tester, find.byKey(const Key('save-session-button')));

      final saved = await vault.read();
      expect(saved, isNotNull);
      expect(find.text('Token sesi tersimpan'), findsOneWidget);
      expect(find.text('Tersimpan & terverifikasi'), findsOneWidget);
      expect(find.text('Belum ada sesi demo'), findsNothing);
      final maskedAccess =
          '•••• ${saved!.accessToken.substring(saved.accessToken.length - 4)}';
      expect(find.text(maskedAccess), findsOneWidget);
      expect(find.textContaining(saved.accessToken), findsNothing);
      expect(find.textContaining(saved.refreshToken), findsNothing);
      expect(
        find.text(
          'Sesi demo disimpan dan diverifikasi (akses 15 menit, refresh 7 hari)',
        ),
        findsOneWidget,
      );

      await _tapVisible(tester, find.byKey(const Key('rotate-session-button')));

      final rotated = await vault.read();
      expect(rotated, isNotNull);
      expect(rotated!.accessToken, isNot(saved.accessToken));
      expect(rotated.refreshToken, isNot(saved.refreshToken));
      expect(
        find.text(
          'Token dirotasi: access dan refresh baru disimpan, yang lama diganti',
        ),
        findsOneWidget,
      );
      expect(find.textContaining(saved.accessToken), findsNothing);
      expect(find.textContaining(rotated.accessToken), findsNothing);

      await _tapVisible(tester, find.byKey(const Key('logout-session-button')));

      expect(await vault.read(), isNull);
      expect(find.text('Belum ada sesi demo'), findsOneWidget);
      expect(
        find.text(
          'Logout: access dan refresh dihapus dari Demo web - memori sesi',
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('nav-home')));
      await tester.pumpAndSettle();
      expect(guard.disableCalls, 1);

      await tester.tap(find.byKey(const Key('nav-hardening')));
      await tester.pumpAndSettle();
      expect(guard.disableCalls, 1);
    },
  );

  testWidgets(
    'Sesi dengan SecureSessionVault menulis ke flutter_secure_storage dan berlabel perangkat',
    (tester) async {
      final raw = <String, String>{};
      FlutterSecureStorage.setMockInitialValues(raw);
      const storage = FlutterSecureStorage(
        aOptions: AndroidOptions(storageNamespace: 'amanah_vault'),
      );
      final vault = const SecureSessionVault(storage);
      final guard = _FakeGuard();
      await tester.pumpWidget(_buildApp(vault: vault, guard: guard));
      await tester.pumpAndSettle();

      expect(find.text('Mode perangkat aman'), findsOneWidget);
      expect(find.text('Mode demo web yang jujur'), findsNothing);

      await tester.tap(find.byKey(const Key('nav-session')));
      await tester.pumpAndSettle();

      expect(find.text('Keystore / Keychain perangkat'), findsOneWidget);
      expect(find.text('PERANGKAT'), findsOneWidget);
      expect(find.text('Secure storage perangkat'), findsOneWidget);
      expect(guard.enableCalls, 1);

      await _tapVisible(tester, find.byKey(const Key('save-session-button')));

      expect(
        raw.keys,
        containsAll(<String>[
          SecureSessionVault.accessKey,
          SecureSessionVault.refreshKey,
          SecureSessionVault.issuedAtKey,
          SecureSessionVault.accessTtlKey,
          SecureSessionVault.refreshTtlKey,
        ]),
      );
      final access = raw[SecureSessionVault.accessKey]!;
      expect(access, startsWith('DEMO_ACCESS_'));
      expect(find.text('Token sesi tersimpan'), findsOneWidget);
      expect(find.textContaining(access), findsNothing);

      await _tapVisible(tester, find.byKey(const Key('logout-session-button')));

      expect(raw, isEmpty);
      expect(find.text('Belum ada sesi demo'), findsOneWidget);
    },
  );

  testWidgets(
    'Sesi menampilkan error ramah saat vault gagal dibaca dan ditulis',
    (tester) async {
      await tester.pumpWidget(_buildApp(vault: _BrokenVault()));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('nav-session')));
      await tester.pumpAndSettle();

      expect(find.text('Gagal membaca vault dengan aman.'), findsOneWidget);
      expect(
        find.text('Gagal membaca vault; sesi tidak dimuat'),
        findsOneWidget,
      );
      expect(find.textContaining('Bad state'), findsNothing);
      expect(find.textContaining('StateError'), findsNothing);

      await _tapVisible(tester, find.byKey(const Key('save-session-button')));

      expect(find.text('Gagal menyimpan sesi ke vault.'), findsOneWidget);
      expect(
        find.text(
          'Penyimpanan sesi gagal; tidak ada token yang ditulis ke log',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('DEMO_'), findsNothing);
    },
  );

  testWidgets('guard nonaktif di web tidak diklaim aktif pada tab Sesi', (
    tester,
  ) async {
    final guard = _FakeGuard(supported: false);
    await tester.pumpWidget(_buildApp(guard: guard));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('nav-session')));
    await tester.pumpAndSettle();

    expect(guard.enableCalls, 1);
    expect(find.text('AKTIF'), findsNothing);
    expect(find.text('TIDAK DI WEB'), findsOneWidget);
    expect(find.textContaining('hanya tersedia di Android'), findsOneWidget);
  });

  testWidgets('Log aman: muat mentah, redaksi sembilan nilai, lalu bersihkan', (
    tester,
  ) async {
    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('nav-log')));
    await tester.pumpAndSettle();

    expect(find.text('Log aman'), findsOneWidget);
    expect(find.textContaining('Belum ada entri'), findsOneWidget);
    expect(find.textContaining('[REDACTED]'), findsNothing);

    await _tapVisible(tester, find.byKey(const Key('load-log-button')));

    expect(
      find.text('CONTOH MENTAH (SINTETIS) - BELUM DIREDAKSI'),
      findsOneWidget,
    );
    expect(find.textContaining('9 nilai disamarkan'), findsNothing);

    await _tapVisible(tester, find.byKey(const Key('redact-log-button')));

    expect(
      find.text('9 nilai disamarkan dari 6 baris contoh sintetis'),
      findsOneWidget,
    );
    expect(
      find.text('Contoh log sintetis diredaksi: 9 nilai disamarkan'),
      findsOneWidget,
    );
    expect(find.text('SESUDAH - HASIL REDAKSI'), findsOneWidget);
    expect(find.text('SEBELUM - CONTOH MENTAH (SINTETIS)'), findsOneWidget);

    final redactedPanel = tester.widget<Text>(
      find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            widget.data != null &&
            widget.data!.contains('INFO login email=[EMAIL]'),
      ),
    );
    expect(redactedPanel.data, contains('[NIK]'));
    expect(redactedPanel.data, contains('[BEARER]'));
    expect(redactedPanel.data, contains('[PHONE]'));
    expect(redactedPanel.data, contains('[HEX_ID]'));
    expect(redactedPanel.data, contains('"password":"[REDACTED]"'));
    expect(redactedPanel.data, isNot(contains('mahasiswa@example.test')));
    expect(redactedPanel.data, isNot(contains('DEMO_ACCESS_TOKEN_SINTETIS')));
    expect(redactedPanel.data, isNot(contains('DEMO_SIGNATURE')));
    expect(redactedPanel.data, isNot(contains('0000000000000000')));

    // Panel mentah tetap menampilkan contoh sintetis apa adanya untuk dibandingkan.
    final rawPanel = tester.widget<Text>(
      find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            widget.data != null &&
            widget.data!.contains('Bearer DEMO_ACCESS_TOKEN_SINTETIS'),
      ),
    );
    expect(rawPanel.data, contains('mahasiswa@example.test'));

    await _tapVisible(tester, find.byKey(const Key('clear-log-button')));

    expect(find.textContaining('Belum ada entri'), findsOneWidget);
    expect(find.text('SESUDAH - HASIL REDAKSI'), findsNothing);
    expect(find.textContaining('[REDACTED]'), findsNothing);
  });

  testWidgets(
    'Hardening menampilkan tujuh kontrol, konfigurasi, dan keterbatasan jujur',
    (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('nav-hardening')));
      await tester.pumpAndSettle();

      expect(find.text('Hardening rilis'), findsOneWidget);
      expect(find.text('7 kontrol terpasang'), findsOneWidget);
      expect(find.text('TERPASANG'), findsNWidgets(7));
      expect(find.text('API_BASE_URL'), findsOneWidget);
      expect(find.text('https://api.example.test'), findsOneWidget);
      expect(find.text('APP_ENV'), findsOneWidget);
      expect(find.text('uji'), findsOneWidget);
      expect(
        find.textContaining('--obfuscate --split-debug-info'),
        findsWidgets,
      );
      expect(
        find.textContaining('Tidak ada perangkat atau emulator'),
        findsOneWidget,
      );
      expect(find.textContaining('run-as'), findsWidgets);
      expect(find.textContaining('debug key lokal'), findsOneWidget);
    },
  );

  testWidgets(
    'tata letak mobile 390x780 dapat digulir sampai bawah di semua tab tanpa error',
    (tester) async {
      tester.view.physicalSize = const Size(780, 1560);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);

      final vault = MemorySessionVault();
      await tester.pumpWidget(_buildApp(vault: vault));
      await tester.pumpAndSettle();

      Future<void> scrollToEnd(String scrollKey) async {
        final finder = find.byKey(PageStorageKey<String>(scrollKey));
        expect(finder, findsOneWidget);
        for (var i = 0; i < 6; i++) {
          await tester.drag(finder, const Offset(0, -420));
          await tester.pumpAndSettle();
        }
      }

      await scrollToEnd('beranda-scroll');
      expect(find.text('Batas bukti'), findsOneWidget);

      await tester.tap(find.byKey(const Key('nav-session')));
      await tester.pumpAndSettle();
      await _tapVisible(tester, find.byKey(const Key('save-session-button')));
      await scrollToEnd('session-scroll');
      expect(find.text('Prinsip yang diterapkan'), findsOneWidget);

      await tester.tap(find.byKey(const Key('nav-log')));
      await tester.pumpAndSettle();
      await _tapVisible(tester, find.byKey(const Key('redact-log-button')));
      await scrollToEnd('log-scroll');
      expect(
        find.textContaining('Data sintetis, bukan kredensial nyata.'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('nav-hardening')));
      await tester.pumpAndSettle();
      await scrollToEnd('hardening-scroll');
      expect(
        find.textContaining('APK release masih ditandatangani'),
        findsOneWidget,
      );

      expect(tester.takeException(), isNull);
    },
  );
}
