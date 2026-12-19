import 'package:flutter_test/flutter_test.dart';
import 'package:week14_deployment/core/secret_sentinel.dart';

void main() {
  group('SecretSentinel path', () {
    test('menolak berkas konfigurasi sensitif', () {
      expect(
        SecretSentinel.isBlockedPath('android/app/google-services.json'),
        isTrue,
      );
      expect(SecretSentinel.isBlockedPath('android/key.properties'), isTrue);
      expect(SecretSentinel.isBlockedPath('.env'), isTrue);
      expect(
        SecretSentinel.isBlockedPath('ios/Runner/GoogleService-Info.plist'),
        isTrue,
      );
    });

    test('menolak material signing dan kunci privat', () {
      expect(
        SecretSentinel.isBlockedPath('android/app/upload-keystore.jks'),
        isTrue,
      );
      expect(SecretSentinel.isBlockedPath('certs/release.p12'), isTrue);
      expect(SecretSentinel.isBlockedPath('keys/server.PEM'), isTrue);
      expect(SecretSentinel.isBlockedPath('tool/local.keystore'), isTrue);
    });

    test('menerima berkas sumber dan dokumentasi biasa', () {
      expect(SecretSentinel.isBlockedPath('lib/main.dart'), isFalse);
      expect(SecretSentinel.isBlockedPath('docs/release-report.md'), isFalse);
      expect(SecretSentinel.isBlockedPath('test/widget_test.dart'), isFalse);
    });

    test('inspectPath mengembalikan satu temuan untuk path terlarang', () {
      final issues = SecretSentinel.inspectPath('android/key.properties');

      expect(issues, hasLength(1));
      expect(issues.single.path, 'android/key.properties');
      expect(issues.single.reason, contains('terlarang'));
      expect(SecretSentinel.inspectPath('lib/app.dart'), isEmpty);
    });
  });

  group('SecretSentinel konten', () {
    test('mendeteksi blok private key', () {
      final content =
          '-----BEGIN '
          'RSA PRIVATE KEY-----\nMIIEowIBAAKCAQEA\n';

      final issues = SecretSentinel.inspectContent('catatan.txt', content);

      expect(issues, hasLength(1));
      expect(issues.single.reason, contains('private key'));
    });

    test('mendeteksi Google API key', () {
      final content =
          'kunci: "AI'
          'za'
          '${'A' * 35}"';

      final issues = SecretSentinel.inspectContent('lib/config.dart', content);

      expect(issues.single.reason, contains('Google'));
    });

    test('mendeteksi GitHub token', () {
      final content =
          'token: gh'
          'p_${'a' * 36}';

      final issues = SecretSentinel.inspectContent('lib/config.dart', content);

      expect(issues.single.reason, contains('GitHub'));
    });

    test('mendeteksi AWS access key', () {
      final content =
          'AK'
          'IA${'B' * 16}';

      final issues = SecretSentinel.inspectContent('lib/config.dart', content);

      expect(issues.single.reason, contains('AWS'));
    });

    test('mendeteksi kredensial hardcoded', () {
      const keyName =
          'pass'
          'word';
      final content = "$keyName = 'rahasia12345'";

      final issues = SecretSentinel.inspectContent('lib/config.dart', content);

      expect(issues.single.path, 'lib/config.dart');
      expect(issues.single.reason, contains('hardcoded'));
    });

    test('teks biasa tidak menghasilkan temuan', () {
      const content = 'beta_feedback_sent screen_name=beta_feedback_page';

      expect(SecretSentinel.inspectContent('README.md', content), isEmpty);
    });

    test('inspectFile menggabungkan temuan path dan isi', () {
      const keyName = 'token';
      final content = "$keyName = 'nilairahasia123'";
      final issues = SecretSentinel.inspectFile('config/.env', content);

      expect(issues.length, greaterThanOrEqualTo(2));
    });

    test('inspectFile tanpa konten tetap memeriksa path', () {
      expect(
        SecretSentinel.inspectFile('android/app/release.jks', null),
        hasLength(1),
      );
      expect(SecretSentinel.inspectFile('catatan.txt', null), isEmpty);
    });
  });
}
