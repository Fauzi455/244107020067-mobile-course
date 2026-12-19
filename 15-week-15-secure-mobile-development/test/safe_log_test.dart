import 'package:flutter_test/flutter_test.dart';
import 'package:week15_secure_mobile/core/safe_log.dart';

void main() {
  group('SafeLog', () {
    test('meredaksi pesan sebelum disimpan dan menghitung penyamaran', () {
      final log = SafeLog(clock: () => DateTime(2026, 12, 18, 9, 5, 7));

      final entry = log.write(
        'INFO',
        'login user=budi@example.test',
      ); // sintetis

      expect(entry.message, 'login user=[EMAIL]');
      expect(entry.redactions, 1);
      expect(entry.level, 'INFO');
      expect(entry.timeLabel, '09:05:07');
      expect(log.entries.single.message, isNot(contains('example.test')));
    });

    test('entri terbaru berada di urutan pertama', () {
      var tick = 0;
      final log = SafeLog(clock: () => DateTime(2026, 12, 18, 9, 0, tick++));

      log.write('INFO', 'pertama');
      log.write('WARN', 'kedua');

      expect(log.entries, hasLength(2));
      expect(log.entries.first.message, 'kedua');
      expect(log.entries.first.level, 'WARN');
      expect(log.entries.last.message, 'pertama');
    });

    test('pesan biasa disimpan apa adanya dengan nol penyamaran', () {
      final log = SafeLog(clock: () => DateTime(2026, 12, 18, 10, 30));

      final entry = log.write('INFO', 'aplikasi siap');

      expect(entry.message, 'aplikasi siap');
      expect(entry.redactions, 0);
      expect(entry.timeLabel, '10:30:00');
    });

    test('clear mengosongkan buffer dan daftar entri tidak bisa diubah', () {
      final log = SafeLog(clock: () => DateTime(2026, 12, 18, 10, 30));
      log.write('INFO', 'satu');

      expect(() => log.entries.add(log.entries.first), throwsUnsupportedError);

      log.clear();

      expect(log.entries, isEmpty);
    });
  });
}
