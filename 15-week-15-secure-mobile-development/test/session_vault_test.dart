import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week15_secure_mobile/core/session_tokens.dart';
import 'package:week15_secure_mobile/data/secure_session_vault.dart';
import 'package:week15_secure_mobile/data/session_vault.dart';

void main() {
  final issuedAt = DateTime(2026, 12, 18, 2, 15, 0, 123);
  final tokens = SessionTokens(
    accessToken: 'DEMO_ACCESS_SINTETIS_AAAA',
    refreshToken: 'DEMO_REFRESH_SINTETIS_BBBB',
    issuedAt: issuedAt,
  );

  group('MemorySessionVault', () {
    test('menyimpan, membaca, dan menghapus di memori', () async {
      final vault = MemorySessionVault();

      expect(vault.kind, 'memory');
      expect(vault.label, contains('memori'));
      expect(await vault.read(), isNull);

      await vault.save(tokens);
      final read = await vault.read();

      expect(read, isNotNull);
      expect(read!.accessToken, tokens.accessToken);
      expect(read.refreshToken, tokens.refreshToken);

      await vault.clear();

      expect(await vault.read(), isNull);
    });
  });

  group('SecureSessionVault', () {
    late Map<String, String> raw;
    late FlutterSecureStorage storage;
    late SecureSessionVault vault;

    setUp(() {
      raw = <String, String>{};
      FlutterSecureStorage.setMockInitialValues(raw);
      storage = const FlutterSecureStorage(
        aOptions: AndroidOptions(storageNamespace: 'amanah_vault'),
      );
      vault = SecureSessionVault(storage);
    });

    test('memakai kontrak vault perangkat yang jujur', () {
      expect(vault.kind, 'secure');
      expect(vault.label, contains('Keystore'));
    });

    test('menulis kelima kunci lewat flutter_secure_storage', () async {
      await vault.save(tokens);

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
      expect(raw[SecureSessionVault.accessKey], tokens.accessToken);
      expect(raw[SecureSessionVault.refreshKey], tokens.refreshToken);
      expect(
        raw[SecureSessionVault.issuedAtKey],
        issuedAt.toUtc().toIso8601String(),
      );
      expect(raw[SecureSessionVault.accessTtlKey], '900');
      expect(raw[SecureSessionVault.refreshTtlKey], '604800');
      expect(raw.containsKey('flutter.amanah.access_token'), isFalse);
    });

    test('membaca kembali token dengan nilai yang sama', () async {
      await vault.save(tokens);

      final read = await vault.read();

      expect(read, isNotNull);
      expect(read!.accessToken, tokens.accessToken);
      expect(read.refreshToken, tokens.refreshToken);
      expect(read.issuedAt.isAtSameMomentAs(issuedAt), isTrue);
      expect(read.accessTtl, const Duration(minutes: 15));
      expect(read.refreshTtl, const Duration(days: 7));
    });

    test('mengembalikan null bila data belum lengkap', () async {
      await storage.write(
        key: SecureSessionVault.accessKey,
        value: tokens.accessToken,
      );

      expect(await vault.read(), isNull);
    });

    test('mengembalikan null bila timestamp rusak', () async {
      raw[SecureSessionVault.accessKey] = tokens.accessToken;
      raw[SecureSessionVault.refreshKey] = tokens.refreshToken;
      raw[SecureSessionVault.issuedAtKey] = 'bukan-tanggal';

      expect(await vault.read(), isNull);
    });

    test(
      'memakai TTL bawaan bila nilai TTL rusak atau tidak positif',
      () async {
        raw[SecureSessionVault.accessKey] = tokens.accessToken;
        raw[SecureSessionVault.refreshKey] = tokens.refreshToken;
        raw[SecureSessionVault.issuedAtKey] = issuedAt
            .toUtc()
            .toIso8601String();
        raw[SecureSessionVault.accessTtlKey] = '0';
        raw[SecureSessionVault.refreshTtlKey] = 'abc';

        final read = await vault.read();

        expect(read, isNotNull);
        expect(read!.accessTtl, const Duration(minutes: 15));
        expect(read.refreshTtl, const Duration(days: 7));
      },
    );

    test('clear menghapus semua kunci milik aplikasi', () async {
      await vault.save(tokens);
      raw['kunci.lain'] = 'tetap';

      await vault.clear();

      expect(
        raw.keys,
        isNot(
          contains(
            anyOf(
              SecureSessionVault.accessKey,
              SecureSessionVault.refreshKey,
              SecureSessionVault.issuedAtKey,
              SecureSessionVault.accessTtlKey,
              SecureSessionVault.refreshTtlKey,
            ),
          ),
        ),
      );
      expect(raw['kunci.lain'], 'tetap');
      expect(await vault.read(), isNull);
    });
  });
}
