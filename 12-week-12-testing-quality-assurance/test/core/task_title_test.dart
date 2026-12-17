import 'package:flutter_test/flutter_test.dart';
import 'package:week12_testing/core/task_title.dart';

void main() {
  group('validateTaskTitle', () {
    test('menerima judul yang berisi teks', () {
      // Arrange
      const input = 'Belajar Flutter';

      // Act
      final result = validateTaskTitle(input);

      // Assert
      expect(result, isNull);
    });

    test('menolak teks kosong', () {
      expect(validateTaskTitle(''), 'Judul tugas tidak boleh kosong.');
    });

    test('menolak teks yang hanya berisi spasi', () {
      expect(validateTaskTitle('   '), 'Judul tugas tidak boleh kosong.');
    });

    test('menolak teks yang hanya berisi tab dan baris baru', () {
      expect(validateTaskTitle('\t\n  '), 'Judul tugas tidak boleh kosong.');
    });

    test('menerima judul tepat pada batas panjang', () {
      final input = 'a' * taskTitleMaxLength;

      expect(validateTaskTitle(input), isNull);
    });

    test('menolak judul satu karakter melebihi batas', () {
      final input = 'a' * (taskTitleMaxLength + 1);

      expect(
        validateTaskTitle(input),
        'Judul tugas maksimal $taskTitleMaxLength karakter.',
      );
    });

    test('mengabaikan spasi tepi saat menghitung panjang', () {
      // 58 karakter + 2 spasi di kiri dan kanan tetap dianggap 58 karakter.
      final input = '  ${'a' * (taskTitleMaxLength - 2)}  ';

      expect(isValidTaskTitle(input), isTrue);
    });
  });

  group('isValidTaskTitle', () {
    test('true untuk judul berisi teks', () {
      expect(isValidTaskTitle('Review pull request'), isTrue);
    });

    test('false untuk string kosong', () {
      expect(isValidTaskTitle(''), isFalse);
    });

    test('false untuk spasi saja', () {
      expect(isValidTaskTitle('    '), isFalse);
    });
  });
}
