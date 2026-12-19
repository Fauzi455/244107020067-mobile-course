import 'package:flutter_test/flutter_test.dart';
import 'package:week14_deployment/core/telemetry_sanitizer.dart';

void main() {
  group('TelemetrySanitizer.isForbiddenKey', () {
    test('mengenali nama parameter sensitif tanpa peduli huruf besar', () {
      expect(TelemetrySanitizer.isForbiddenKey('email'), isTrue);
      expect(TelemetrySanitizer.isForbiddenKey('User_Token'), isTrue);
      expect(TelemetrySanitizer.isForbiddenKey('apiKey'), isTrue);
      expect(TelemetrySanitizer.isForbiddenKey('nomor_phone'), isTrue);
      expect(TelemetrySanitizer.isForbiddenKey('catatan_tester'), isTrue);
    });

    test('nama parameter aman tetap diterima', () {
      expect(TelemetrySanitizer.isForbiddenKey('screen_name'), isFalse);
      expect(TelemetrySanitizer.isForbiddenKey('build_number'), isFalse);
      expect(TelemetrySanitizer.isForbiddenKey('mode'), isFalse);
    });
  });

  group('TelemetrySanitizer.sanitizeParameters', () {
    test('membuang kunci sensitif dan mempertahankan primitif aman', () {
      final result = TelemetrySanitizer.sanitizeParameters(<String, Object?>{
        'screen_name': 'beta_feedback_page',
        'build_number': 5,
        'is_beta': true,
        'user_email': 'tester@example.com',
        'authorization': 'Bearer abc.def.ghi',
        'session_id': 'abc123',
      });

      expect(result, <String, Object>{
        'screen_name': 'beta_feedback_page',
        'build_number': 5,
        'is_beta': true,
      });
    });

    test('membuang nilai string yang mengandung email', () {
      final result = TelemetrySanitizer.sanitizeParameters(<String, Object?>{
        'screen_name': 'hubungi tester@example.com',
        'mode': 'beta',
      });

      expect(result, <String, Object>{'mode': 'beta'});
    });

    test('membuang nilai string yang mengandung token', () {
      final result = TelemetrySanitizer.sanitizeParameters(<String, Object?>{
        'screen_name': 'ghp_abcdefghijklmnop',
        'mode': 'beta',
      });

      expect(result, <String, Object>{'mode': 'beta'});
    });

    test('membuang nilai null dan tipe yang tidak dikenal', () {
      final result = TelemetrySanitizer.sanitizeParameters(<String, Object?>{
        'screen_name': 'beta_feedback_page',
        'kosong': null,
        'daftar': <String>['a'],
      });

      expect(result, <String, Object>{'screen_name': 'beta_feedback_page'});
    });

    test('map kosong tetap kosong', () {
      expect(
        TelemetrySanitizer.sanitizeParameters(<String, Object?>{}),
        isEmpty,
      );
    });
  });

  group('TelemetrySanitizer.redactForAi', () {
    test('menyamarkan header Authorization', () {
      final result = TelemetrySanitizer.redactForAi(
        'Authorization: Bearer rahasia.token.123',
      );

      expect(result, contains('Authorization=[REDACTED]'));
      expect(result, isNot(contains('rahasia.token.123')));
    });

    test('menyamarkan bearer token mandiri', () {
      final result = TelemetrySanitizer.redactForAi(
        'header Bearer abc.def-ghi',
      );

      expect(result, contains('Bearer [TOKEN]'));
      expect(result, isNot(contains('abc.def-ghi')));
    });

    test('menyamarkan alamat email', () {
      final result = TelemetrySanitizer.redactForAi(
        'laporan dari tester@example.com diterima',
      );

      expect(result, contains('[EMAIL]'));
      expect(result, isNot(contains('tester@example.com')));
    });

    test('menyamarkan pasangan kunci dan nilai sensitif', () {
      final result = TelemetrySanitizer.redactForAi(
        'password="hunter2" token: abc123 user_id=42',
      );

      expect(result, contains('password=[REDACTED]'));
      expect(result, contains('token=[REDACTED]'));
      expect(result, contains('user_id=[REDACTED]'));
      expect(result, isNot(contains('hunter2')));
      expect(result, isNot(contains('abc123')));
    });

    test('menyamarkan token bergaya GitHub dan Firebase', () {
      final result = TelemetrySanitizer.redactForAi(
        'ghp_abcdefgh12345678 dan AIzaSyABCDEFGH12345678',
      );

      expect(result, isNot(contains('ghp_abcdefgh12345678')));
      expect(result, isNot(contains('AIzaSyABCDEFGH12345678')));
      expect(result, contains('[TOKEN]'));
    });

    test('menyamarkan ID heksadesimal panjang', () {
      final result = TelemetrySanitizer.redactForAi(
        'installation 0123456789abcdef0123456789abcdef',
      );

      expect(result, contains('[HEX_ID]'));
      expect(result, isNot(contains('0123456789abcdef0123456789abcdef')));
    });

    test('teks tanpa data sensitif tidak berubah', () {
      const raw = 'beta_feedback_sent screen_name=beta_feedback_page';

      expect(TelemetrySanitizer.redactForAi(raw), raw);
    });
  });
}
