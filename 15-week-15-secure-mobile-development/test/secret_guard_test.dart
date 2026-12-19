// Nilai rahasia palsu sengaja dirangkai dari potongan string agar berkas test
// ini sendiri tidak memicu pola pemindai rahasia repo.
// ignore_for_file: prefer_adjacent_string_concatenation, prefer_interpolation_to_compose_strings

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:week15_secure_mobile/core/secret_guard.dart';

void main() {
  late Directory temp;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('amanah_secret_scan_');
  });

  tearDown(() {
    if (temp.existsSync()) {
      temp.deleteSync(recursive: true);
    }
  });

  String path(String relative) =>
      '${temp.path}${Platform.pathSeparator}$relative';

  void writeText(String relative, String content) {
    final file = File(path(relative));
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(content);
  }

  group('SecretGuard.scan', () {
    test('direktori bersih dinyatakan bersih dan menghitung berkas', () {
      writeText(
        'lib/config.dart',
        "const apiBaseUrl = 'https://api.example.test';\n"
            "const label = 'Amanah';\n",
      );
      File(path('assets/logo.png')).parent.createSync(recursive: true);
      File(path('assets/logo.png'))
          .writeAsBytesSync(<int>[0x89, 0x50, 0x4E, 0x47]);

      final report = SecretGuard().scan(temp);

      expect(report.clean, isTrue);
      expect(report.findings, isEmpty);
      expect(report.forbiddenFiles, isEmpty);
      expect(report.filesScanned, 2);
      expect(report.textFiles, 1);
      expect(report.binaryFiles, 1);
    });

    test('mendeteksi enam jenis rahasia tanpa membocorkan nilai utuh', () {
      final aws = 'AKIA' + 'IOSFODNN7EXAMPLE';
      final google = 'AIza' + 'Sy' + 'A' * 33;
      final github = 'ghp' + '_' + 'B' * 36;
      final jwt =
          'eyJ'
          'hbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.' // sintetis? tidak, baris ini tidak memuat rahasia
          'eyJ'
          'zdWIiOiIxMjM0NTY3ODkwIn0.' // sintetis
          'SflK'
          'xwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c'; // sintetis
      final assignment = 'Z' * 24;
      writeText(
        'lib/bocor.txt',
        'aws = "$aws"\n'
                'google = "$google"\n'
                'github = "$github"\n'
                'header = "-----BEGIN ' +
            'PRIVATE KEY-----"\n'
                'jwt = "$jwt"\n'
                'password = "$assignment"\n',
      );

      final report = SecretGuard().scan(temp);

      expect(report.clean, isFalse);
      expect(report.findings, hasLength(6));
      expect(report.findings.map((f) => f.rule).toSet(), <String>{
        'AWS access key',
        'Google API key',
        'GitHub token',
        'Private key block',
        'JWT',
        'Assignment rahasia',
      });
      expect(report.findings.map((f) => f.line).toSet(), <int>{
        1,
        2,
        3,
        4,
        5,
        6,
      });
      for (final finding in report.findings) {
        expect(finding.preview, contains('***'));
        expect(finding.preview, isNot(contains(aws)));
        expect(finding.preview, isNot(contains(google)));
        expect(finding.preview, isNot(contains(github)));
        expect(finding.preview, isNot(contains(assignment)));
        expect(finding.preview.length, lessThan(12));
      }
      // Tidak ada nilai utuh yang ikut tercetak di toString temuan.
      final rendered = report.findings.join('\n');
      expect(rendered, isNot(contains(aws)));
      expect(rendered, isNot(contains(google)));
      expect(rendered, isNot(contains(github)));
    });

    test('nilai sintetis berpenanda diizinkan', () {
      final google = 'AIza' + 'Sy' + 'D' * 33;
      writeText(
        'lib/contoh.dart',
        '// nilai sintetis untuk dokumentasi: $google\n'
            "const token = 'DEMO_ACCESS_TOKEN_SINTETIS';\n",
      );

      final report = SecretGuard().scan(temp);

      expect(report.clean, isTrue);
      expect(report.findings, isEmpty);
    });

    test(
      'melaporkan berkas terlarang: keystore, env, dan konfigurasi cloud',
      () {
        writeText('key.properties', 'storePassword=demo');
        writeText('android/app/google-services.json', '{}');
        writeText('android/app/upload.jks', 'bukan-keystore-nyata');
        writeText('lib/firebase_options.dart', '// dibangkitkan flutterfire');
        writeText('.env', 'APP_ENV=demo');

        final report = SecretGuard().scan(temp);

        expect(report.clean, isFalse);
        expect(report.forbiddenFiles.toSet(), <String>{
          'key.properties',
          'android/app/google-services.json',
          'android/app/upload.jks',
          'lib/firebase_options.dart',
          '.env',
        });
        expect(report.findings, hasLength(5));
        expect(
          report.findings.every((f) => f.rule == 'Nama berkas terlarang'),
          isTrue,
        );
      },
    );

    test('melewati direktori build, node_modules, dan screenshots', () {
      final aws = 'AKIA' + 'IOSFODNN7EXAMPLE';
      writeText('build/rahasia.txt', aws);
      writeText('node_modules/pkg/index.js', 'const k = "$aws";');
      writeText('screenshots/bukti.png', aws);
      writeText('lib/aman.dart', '// tidak ada rahasia');

      final report = SecretGuard().scan(temp);

      expect(report.clean, isTrue);
      expect(report.filesScanned, 1);
      expect(report.textFiles, 1);
    });
  });
}
