import 'package:flutter_test/flutter_test.dart';
import 'package:week8_review_notes/core/note_validator.dart';

void main() {
  group('validateNoteTitle', () {
    test('menolak judul kosong', () {
      expect(validateNoteTitle(''), 'Judul tidak boleh kosong.');
    });

    test('menolak judul yang hanya berisi spasi', () {
      expect(validateNoteTitle('   \t  '), 'Judul tidak boleh kosong.');
    });

    test('menerima judul normal dan memangkas spasi', () {
      expect(validateNoteTitle('  Belanja mingguan  '), isNull);
    });

    test('menolak judul lebih dari 80 karakter', () {
      final tooLong = 'a' * (maxNoteTitleLength + 1);
      expect(
        validateNoteTitle(tooLong),
        'Judul maksimal $maxNoteTitleLength karakter.',
      );
    });

    test('menerima judul tepat 80 karakter', () {
      final max = 'a' * maxNoteTitleLength;
      expect(validateNoteTitle(max), isNull);
    });
  });
}
