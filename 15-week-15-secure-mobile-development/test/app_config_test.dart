import 'package:flutter_test/flutter_test.dart';
import 'package:week15_secure_mobile/core/app_config.dart';

void main() {
  group('AppConfig', () {
    test('menerima URL HTTPS dan memangkas spasi', () {
      final config = AppConfig.validate(
        apiBaseUrl: '  https://api.example.test  ',
        environment: '  demo  ',
      );

      expect(config.apiBaseUrl, 'https://api.example.test');
      expect(config.environment, 'demo');
      expect(config.host, 'api.example.test');
      expect(config.isHttps, isTrue);
      expect(config.apiUri.scheme, 'https');
    });

    test('menolak HTTP polos', () {
      expect(
        () => AppConfig.validate(apiBaseUrl: 'http://api.example.test'),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('HTTPS'),
          ),
        ),
      );
    });

    test('menolak URL kosong atau berspasi', () {
      expect(() => AppConfig.validate(apiBaseUrl: ''), throwsFormatException);
      expect(
        () => AppConfig.validate(apiBaseUrl: 'https://api.example.test/a b'),
        throwsFormatException,
      );
    });

    test('menolak URL tanpa host', () {
      expect(
        () => AppConfig.validate(apiBaseUrl: 'https://'),
        throwsFormatException,
      );
      expect(
        () => AppConfig.validate(apiBaseUrl: 'bukan url'),
        throwsFormatException,
      );
    });

    test('menolak kredensial yang tertanam di URL', () {
      expect(
        () => AppConfig.validate(
          apiBaseUrl: 'https://user:rahasia@api.example.test',
        ),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('kredensial'),
          ),
        ),
      );
    });

    test('menolak query dan fragmen pada URL konfigurasi', () {
      expect(
        () => AppConfig.validate(
          apiBaseUrl: 'https://api.example.test/?token=abc',
        ),
        throwsFormatException,
      );
      expect(
        () =>
            AppConfig.validate(apiBaseUrl: 'https://api.example.test/#bagian'),
        throwsFormatException,
      );
    });

    test('menolak environment kosong', () {
      expect(
        () => AppConfig.validate(
          apiBaseUrl: 'https://api.example.test',
          environment: '   ',
        ),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('environment'),
          ),
        ),
      );
    });

    test('nilai bawaan fromEnvironment memakai HTTPS dan domain contoh', () {
      final config = AppConfig.fromEnvironment();

      // Jika test dijalankan dengan --dart-define, nilai itu yang dipakai;
      // yang penting kontrak HTTPS tetap terjaga.
      expect(config.isHttps, isTrue);
      expect(config.environment, isNotEmpty);
      expect(config.apiBaseUrl, isNot(contains('@')));
    });
  });
}
