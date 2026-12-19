import 'package:flutter_test/flutter_test.dart';
import 'package:week15_secure_mobile/core/log_redactor.dart';
import 'package:week15_secure_mobile/data/demo_log_samples.dart';

void main() {
  group('LogRedactor', () {
    test('mendaftarkan sembilan pola', () {
      expect(LogRedactor.ruleLabels, hasLength(9));
      expect(LogRedactor.ruleLabels.toSet(), hasLength(9));
    });

    test('menyamarkan JWT utuh', () {
      // Dirangkai dari potongan agar pemindai rahasia repo tidak menandainya.
      final jwt =
          'eyJ'
          'hbGciOiJIUzI1NiJ9.' // sintetis
          'eyJ'
          'zdWIiOiIxMjM0NTY3ODkwIn0.' // sintetis
          'SflK'
          'xwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c'; // sintetis

      final result = LogRedactor.redactWithCount('token=$jwt');

      expect(result.count, 1);
      expect(result.text, 'token=[JWT]');
      expect(result.text, isNot(contains(jwt)));
    });

    test('menyamarkan Bearer dan Basic auth', () {
      const raw =
          'Authorization: Bearer DEMO_ACCESS_TOKEN_SINTETIS\n'
          'authorization: Basic DEMO_BASE64_SINTETIS==';

      final result = LogRedactor.redactWithCount(raw);

      expect(result.count, 2);
      expect(
        result.text,
        'Authorization: Bearer [BEARER]\n'
        'authorization: Basic [BASIC]',
      );
    });

    test('menyamarkan email, NIK, dan nomor telepon', () {
      const raw =
          'email=budi@example.test dan rina.s@kampus.example.org\n' // sintetis
          'nik=0000000000000000 phone=+62812-3456-7890 atau 0812-3456-7890';

      final result = LogRedactor.redactWithCount(raw);
      final lines = result.text.split('\n');

      expect(result.count, 5);
      expect(lines[0], 'email=[EMAIL] dan [EMAIL]');
      expect(lines[1], 'nik=[NIK] phone=[PHONE] atau [PHONE]');
      expect(result.text, isNot(contains('example.test')));
      expect(result.text, isNot(contains('0000000000000000')));
      expect(result.text, isNot(contains('3456')));
    });

    test('menyamarkan ID heksadesimal panjang tanpa merusak teks lain', () {
      const raw = 'request_id=0123456789abcdef0123456789abcdef selesai';

      final result = LogRedactor.redactWithCount(raw);

      expect(result.count, 1);
      expect(result.text, 'request_id=[HEX_ID] selesai');
    });

    test('menyamarkan parameter URL bertanda tangan', () {
      const raw =
          'GET https://api.example.test/v1/notes?token=DEMO_SIG&expires=1893456000&page=2'; // sintetis

      final result = LogRedactor.redactWithCount(raw);

      expect(result.count, 2);
      expect(
        result.text,
        'GET https://api.example.test/v1/notes?token=[REDACTED]'
        '&expires=[REDACTED]&page=2',
      );
      expect(result.text, isNot(contains('DEMO_SIG')));
    });

    test('menyamarkan assignment token, password, dan api key', () {
      const raw =
          'payload={"password":"DEMO_PASSWORD","api_key":"DEMO_API_KEY"}\n' // sintetis
          'api_key = "DEMO_KEY_SINTETIS" password: DEMO_PASS_SINTETIS';

      final result = LogRedactor.redactWithCount(raw);
      final lines = result.text.split('\n');

      expect(result.count, 4);
      expect(
        lines[0],
        'payload={"password":"[REDACTED]","api_key":"[REDACTED]"}',
      );
      expect(lines[1], 'api_key = "[REDACTED]" password: [REDACTED]');
    });

    test('menyamarkan blok private key multi-baris', () {
      const raw =
          'mulai\n'
          '-----BEGIN PRIVATE KEY-----\n' // sintetis
          'DEMO_BARIS_SATU\n'
          'DEMO_BARIS_DUA\n'
          '-----END PRIVATE KEY-----\n'
          'selesai';

      final result = LogRedactor.redactWithCount(raw);

      expect(result.count, 1);
      expect(result.text, 'mulai\n[PRIVATE_KEY]\nselesai');
      expect(result.text, isNot(contains('DEMO_BARIS')));
    });

    test('teks biasa tidak diubah dan dihitung nol', () {
      const raw = 'INFO aplikasi siap, 12 catatan dimuat dalam 340 ms';

      final result = LogRedactor.redactWithCount(raw);

      expect(result.count, 0);
      expect(result.text, raw);
    });

    test('contoh log sintetis menghasilkan sembilan penyamaran', () {
      final result = LogRedactor.redactWithCount(DemoLogSamples.raw);

      expect(result.count, 9);
      expect(result.text, isNot(contains('mahasiswa@example.test')));
      expect(result.text, isNot(contains('DEMO_ACCESS_TOKEN')));
      expect(result.text, isNot(contains('DEMO_SIGNATURE')));
      expect(result.text, isNot(contains('DEMO_PASSWORD')));
      expect(result.text, isNot(contains('DEMO_API_KEY')));
      expect(result.text, isNot(contains('0000000000000000')));
      expect(result.text, isNot(contains('0800-0000-0000')));
      expect(result.text, isNot(contains('0123456789abcdef0123456789abcdef')));
      expect(result.text.split('\n'), hasLength(6));
    });

    test('idempoten: hasil redaksi tidak berubah saat diredaksi ulang', () {
      final first = LogRedactor.redactWithCount(DemoLogSamples.raw);
      final second = LogRedactor.redactWithCount(first.text);

      expect(second.count, 0);
      expect(second.text, first.text);
    });
  });
}
