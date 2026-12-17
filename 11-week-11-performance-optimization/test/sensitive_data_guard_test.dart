import 'package:flutter_test/flutter_test.dart';
import 'package:week11_performance/features/assistant/domain/usecases/sensitive_data_guard.dart';

void main() {
  group('detectSensitiveData', () {
    test('NIK 16 digit terdeteksi', () {
      final hit = detectSensitiveData('NIK saya 3573012345678901');
      expect(hit, isNotNull);
      expect(hit!.label, 'NIK');
    });

    test('nomor HP berawalan 08 terdeteksi', () {
      final hit = detectSensitiveData('Hubungi 081234567890 ya');
      expect(hit, isNotNull);
      expect(hit!.label, 'nomor telepon');
    });

    test('email terdeteksi', () {
      final hit = detectSensitiveData('Email: atha@kampus.ac.id');
      expect(hit, isNotNull);
      expect(hit!.label, 'email');
    });

    test('password/PIN/OTP terdeteksi', () {
      final hit = detectSensitiveData('password: rahasia123');
      expect(hit, isNotNull);
      expect(hit!.label, 'password/PIN/OTP');
    });

    test('teks tanpa data pribadi tidak terdeteksi', () {
      expect(detectSensitiveData('Apa jadwal UTS semester ini?'), isNull);
    });

    test('beberapa data sekaligus: NIK diprioritaskan pertama', () {
      final hit = detectSensitiveData(
        'NIK 3573012345678901, HP 081234567890, email a@b.co',
      );
      expect(hit, isNotNull);
      expect(hit!.label, 'NIK');
    });
  });
}
