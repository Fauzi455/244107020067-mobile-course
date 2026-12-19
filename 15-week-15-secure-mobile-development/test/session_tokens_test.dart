import 'package:flutter_test/flutter_test.dart';
import 'package:week15_secure_mobile/core/session_tokens.dart';

void main() {
  group('SessionTokens', () {
    final issuedAt = DateTime(2026, 12, 18, 9, 0);

    SessionTokens build() => SessionTokens(
      accessToken: 'DEMO_ACCESS_SINTETIS_9F2A',
      refreshToken: 'DEMO_REFRESH_SINTETIS_71BC',
      issuedAt: issuedAt,
    );

    test('menyembunyikan token kecuali empat karakter terakhir', () {
      final tokens = build();

      expect(tokens.maskedAccess, '•••• 9F2A');
      expect(tokens.maskedRefresh, '•••• 71BC');
      expect(tokens.maskedAccess, isNot(contains('DEMO_ACCESS')));
      expect(tokens.maskedRefresh, isNot(contains('DEMO_REFRESH')));
    });

    test('menangani token pendek dan kosong tanpa membocorkan isi', () {
      expect(SessionTokens.maskToken(''), 'tidak ada');
      expect(SessionTokens.maskToken('abcd'), '****');
      expect(SessionTokens.maskToken('abcde'), '•••• bcde');
    });

    test('menghitung waktu kedaluwarsa bawaan 15 menit dan 7 hari', () {
      final tokens = build();

      expect(tokens.accessTtl, const Duration(minutes: 15));
      expect(tokens.refreshTtl, const Duration(days: 7));
      expect(tokens.accessExpiresAt, DateTime(2026, 12, 18, 9, 15));
      expect(tokens.refreshExpiresAt, DateTime(2026, 12, 25, 9, 0));
    });

    test('accessExpiredAt di batas tepat waktu dianggap kedaluwarsa', () {
      final tokens = build();

      expect(
        tokens.accessExpiredAt(DateTime(2026, 12, 18, 9, 14, 59)),
        isFalse,
      );
      expect(tokens.accessExpiredAt(DateTime(2026, 12, 18, 9, 15)), isTrue);
      expect(tokens.accessExpiredAt(DateTime(2026, 12, 18, 10, 0)), isTrue);
    });
  });
}
