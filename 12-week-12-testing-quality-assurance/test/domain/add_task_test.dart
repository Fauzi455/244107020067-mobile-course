import 'package:flutter_test/flutter_test.dart';
import 'package:week12_testing/core/task_failure.dart';
import 'package:week12_testing/domain/entities/task.dart';
import 'package:week12_testing/domain/usecases/add_task.dart';

import '../support/fake_task_repository.dart';

void main() {
  group('AddTask', () {
    test('memangkas spasi tepi lalu menyimpan tugas', () async {
      // Arrange
      final repository = FakeTaskRepository();
      final addTask = AddTask(
        repository,
        clock: () => DateTime.fromMicrosecondsSinceEpoch(1000),
      );

      // Act
      final saved = await addTask(
        title: '  Review modul testing  ',
        category: TaskCategory.proyek,
      );

      // Assert
      expect(saved.title, 'Review modul testing');
      expect(saved.category, TaskCategory.proyek);
      expect(saved.isDone, isFalse);
      expect(saved.id, 'task-1000');
      expect(repository.savedTasks, [saved]);
    });

    test('menolak judul kosong tanpa menyentuh repository', () async {
      final repository = FakeTaskRepository();
      final addTask = AddTask(repository);

      await expectLater(
        addTask(title: '', category: TaskCategory.kuliah),
        throwsA(
          isA<TaskValidationException>().having(
            (failure) => failure.message,
            'message',
            'Judul tugas tidak boleh kosong.',
          ),
        ),
      );

      expect(repository.savedTasks, isEmpty);
    });

    test('menolak judul yang hanya berisi spasi', () async {
      final repository = FakeTaskRepository();
      final addTask = AddTask(repository);

      await expectLater(
        addTask(title: '     ', category: TaskCategory.pribadi),
        throwsA(isA<TaskValidationException>()),
      );

      expect(repository.savedTasks, isEmpty);
    });

    test('menolak judul yang melebihi 60 karakter', () async {
      final repository = FakeTaskRepository();
      final addTask = AddTask(repository);

      await expectLater(
        addTask(title: 'a' * 61, category: TaskCategory.kuliah),
        throwsA(isA<TaskValidationException>()),
      );

      expect(repository.savedTasks, isEmpty);
    });

    test('menolak judul duplikat tanpa membedakan huruf besar/kecil', () async {
      final repository = FakeTaskRepository(
        tasks: const [
          Task(id: 't1', title: 'Baca materi', category: TaskCategory.kuliah),
        ],
      );
      final addTask = AddTask(repository);

      await expectLater(
        addTask(title: 'baca MATERI', category: TaskCategory.proyek),
        throwsA(
          isA<DuplicateTaskException>().having(
            (failure) => failure.message,
            'message',
            contains('sudah ada'),
          ),
        ),
      );

      expect(repository.savedTasks, isEmpty);
    });

    test('meneruskan kegagalan penyimpanan dari repository', () async {
      final repository = FakeTaskRepository(saveError: Exception('disk penuh'));
      final addTask = AddTask(repository);

      await expectLater(
        addTask(title: 'Tugas baru', category: TaskCategory.kuliah),
        throwsA(isA<Exception>()),
      );
    });
  });
}
