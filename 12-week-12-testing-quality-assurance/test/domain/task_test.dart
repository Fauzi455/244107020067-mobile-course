import 'package:flutter_test/flutter_test.dart';
import 'package:week12_testing/domain/entities/task.dart';

void main() {
  group('Task', () {
    const task = Task(
      id: 't1',
      title: 'Review modul',
      category: TaskCategory.proyek,
    );

    test('copyWith hanya mengganti field yang diminta', () {
      final updated = task.copyWith(isDone: true);

      expect(updated.id, 't1');
      expect(updated.title, 'Review modul');
      expect(updated.category, TaskCategory.proyek);
      expect(updated.isDone, isTrue);
    });

    test('copyWith dapat mengganti judul dan kategori sekaligus', () {
      final updated = task.copyWith(
        title: 'Tulis widget test',
        category: TaskCategory.kuliah,
      );

      expect(updated.title, 'Tulis widget test');
      expect(updated.category, TaskCategory.kuliah);
      expect(updated.isDone, isFalse);
    });

    test('dua tugas dengan nilai sama dianggap sama', () {
      const other = Task(
        id: 't1',
        title: 'Review modul',
        category: TaskCategory.proyek,
      );

      expect(task, other);
      expect(task.hashCode, other.hashCode);
    });

    test('status selesai yang berbeda membuat tugas tidak sama', () {
      expect(task, isNot(task.copyWith(isDone: true)));
    });

    test('fromLabel membaca label tanpa membedakan huruf besar/kecil', () {
      expect(TaskCategory.fromLabel('proyek'), TaskCategory.proyek);
      expect(TaskCategory.fromLabel('PRIBADI'), TaskCategory.pribadi);
    });

    test('fromLabel jatuh ke kuliah untuk label yang tidak dikenal', () {
      expect(TaskCategory.fromLabel('lainnya'), TaskCategory.kuliah);
    });

    test('toString memuat id dan judul', () {
      expect(task.toString(), contains('t1'));
      expect(task.toString(), contains('Review modul'));
    });
  });
}
