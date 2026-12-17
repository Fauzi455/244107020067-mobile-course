import 'package:flutter_test/flutter_test.dart';
import 'package:week11_performance/features/assistant/data/datasources/assistant_cache.dart';

void main() {
  group('AssistantCache', () {
    test('jawaban tersimpan bisa dibaca kembali', () {
      final cache = AssistantCache();
      cache.put('Apa itu KRS?', 'KRS adalah Kartu Rencana Studi.');
      expect(cache.get('Apa itu KRS?'), 'KRS adalah Kartu Rencana Studi.');
    });

    test('pencarian cache tidak membedakan huruf besar kecil', () {
      final cache = AssistantCache();
      cache.put('Apa itu KRS?', 'Jawaban tersimpan');
      expect(cache.get('apa itu krs?'), 'Jawaban tersimpan');
    });

    test('prompt berbeda tidak menemukan cache', () {
      final cache = AssistantCache();
      cache.put('Apa itu KRS?', 'Jawaban tersimpan');
      expect(cache.get('Apa itu UKT?'), isNull);
    });

    test('clear menghapus seluruh entri cache', () {
      final cache = AssistantCache();
      cache.put('satu', 'a');
      cache.put('dua', 'b');
      cache.clear();
      expect(cache.get('satu'), isNull);
      expect(cache.get('dua'), isNull);
    });

    test('kapasitas dibatasi (LRU sederhana)', () {
      final cache = AssistantCache(capacity: 2);
      cache.put('satu', 'a');
      cache.put('dua', 'b');
      cache.put('tiga', 'c');
      expect(cache.length, 2);
      expect(cache.get('satu'), isNull);
      expect(cache.get('tiga'), 'c');
    });
  });
}
