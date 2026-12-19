import 'package:flutter_test/flutter_test.dart';
import 'package:week13_cicd/core/secret_guard.dart';

void main() {
  group('SecretGuard.isForbiddenPath', () {
    test('menolak nama berkas sensitif di folder mana pun', () {
      expect(SecretGuard.isForbiddenPath('android/key.properties'), isTrue);
      expect(SecretGuard.isForbiddenPath('.env'), isTrue);
      expect(
        SecretGuard.isForbiddenPath('config/google-services.json'),
        isTrue,
      );
      expect(SecretGuard.isForbiddenPath('keys/id_rsa'), isTrue);
    });

    test('menolak ekstensi keystore dan private key', () {
      expect(SecretGuard.isForbiddenPath('release.jks'), isTrue);
      expect(SecretGuard.isForbiddenPath('upload.keystore'), isTrue);
      expect(SecretGuard.isForbiddenPath('cert.p12'), isTrue);
      expect(SecretGuard.isForbiddenPath('private.pem'), isTrue);
      expect(SecretGuard.isForbiddenPath('secret.key'), isTrue);
    });

    test('menerima berkas proyek biasa', () {
      expect(SecretGuard.isForbiddenPath('lib/main.dart'), isFalse);
      expect(SecretGuard.isForbiddenPath('pubspec.yaml'), isFalse);
      expect(
        SecretGuard.isForbiddenPath('.github/workflows/flutter-ci.yml'),
        isFalse,
      );
      expect(SecretGuard.isForbiddenPath('README.md'), isFalse);
    });
  });

  group('SecretGuard.scanText', () {
    test('mendeteksi private key yang tertanam', () {
      final header = ['-----BEGIN ', 'PRIVATE KEY-----'].join();
      final findings = SecretGuard.scanText('lib/key.dart', '$header\nisi');

      expect(findings, hasLength(1));
      expect(findings.single.reason, contains('Private key'));
    });

    test('mendeteksi kemungkinan Google API key', () {
      final key = ['AI', 'za', 'A' * 35].join();
      final findings = SecretGuard.scanText('lib/config.dart', 'key=$key');

      expect(findings, hasLength(1));
      expect(findings.single.reason, contains('Google API key'));
    });

    test('mendeteksi kemungkinan GitHub token', () {
      final token = ['gh', 'p_', 'a' * 36].join();
      final findings = SecretGuard.scanText('lib/config.dart', token);

      expect(findings, hasLength(1));
      expect(findings.single.reason, contains('GitHub token'));
    });

    test('mendeteksi kemungkinan AWS access key', () {
      final key = ['AK', 'IA', 'A' * 16].join();
      final findings = SecretGuard.scanText('lib/config.dart', key);

      expect(findings, hasLength(1));
      expect(findings.single.reason, contains('AWS access key'));
    });

    test('mendeteksi kredensial hardcoded dengan tanda kutip', () {
      final line = ['pass', 'word = "supersecret123"'].join();
      final findings = SecretGuard.scanText('lib/config.dart', line);

      expect(findings, hasLength(1));
      expect(findings.single.reason, contains('Kredensial hardcoded'));
    });

    test('tidak menandai pembacaan environment atau teks biasa', () {
      expect(
        SecretGuard.scanText(
          'lib/config.dart',
          'final token = Platform.environment["TOKEN"];',
        ),
        isEmpty,
      );
      expect(
        SecretGuard.scanText(
          'README.md',
          'Simpan password di GitHub Actions Secrets.',
        ),
        isEmpty,
      );
    });
  });

  test('scanFile menggabungkan temuan path dan isi', () {
    final content = [
      'API',
      '_KEY=',
      '"',
      ['AI', 'za', 'A' * 35].join(),
      '"',
    ].join();
    final findings = SecretGuard.scanFile('android/key.properties', content);

    expect(findings.length, 2);
    expect(findings.map((finding) => finding.path).toSet(), {
      'android/key.properties',
    });
  });
}
