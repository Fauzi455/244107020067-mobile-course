import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:week12_testing/app.dart';
import 'package:week12_testing/domain/entities/task.dart';

import '../support/fake_task_repository.dart';
import '../support/test_harness.dart';

void main() {
  group('TasksPage', () {
    testWidgets('menampilkan judul halaman, progres, dan daftar tugas', (
      tester,
    ) async {
      // Arrange
      final repository = FakeTaskRepository(
        tasks: const [
          Task(
            id: 't1',
            title: 'Review modul testing',
            category: TaskCategory.proyek,
          ),
          Task(
            id: 't2',
            title: 'Tulis unit test',
            category: TaskCategory.kuliah,
            isDone: true,
          ),
        ],
      );

      // Act
      await pumpTaskApp(tester, repository);

      // Assert
      expect(find.text('Papan Tugas'), findsOneWidget);
      expect(
        find.text('Week 12 · Testing & Quality Assurance'),
        findsOneWidget,
      );
      expect(find.text('1 dari 2 selesai'), findsOneWidget);
      expect(find.text('Review modul testing'), findsOneWidget);
      expect(find.text('Tulis unit test'), findsOneWidget);
    });

    testWidgets('menampilkan empty state saat papan kosong', (tester) async {
      await pumpTaskApp(tester, FakeTaskRepository());

      expect(find.byKey(const Key('tasks-empty')), findsOneWidget);
      expect(find.text('Belum ada tugas'), findsOneWidget);
      expect(find.text('0 dari 0 selesai'), findsOneWidget);
    });

    testWidgets('menampilkan indikator loading selama data dimuat', (
      tester,
    ) async {
      final completer = Completer<void>();
      final repository = FakeTaskRepository(pendingLoad: completer);

      await tester.pumpWidget(TaskQualityApp(repository: repository));
      await tester.pump();

      expect(find.byKey(const Key('tasks-loading')), findsOneWidget);
      expect(find.byKey(const Key('task-list')), findsNothing);

      completer.complete();
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('tasks-loading')), findsNothing);
    });

    testWidgets('menampilkan error lalu memuat ulang lewat tombol coba lagi', (
      tester,
    ) async {
      final repository = FakeTaskRepository(
        tasks: const [Task(id: 't1', title: 'Tugas pulih')],
        loadError: Exception('offline'),
      );
      await pumpTaskApp(tester, repository);

      expect(find.textContaining('Daftar tugas gagal dimuat'), findsOneWidget);
      expect(find.byKey(const Key('retry-button')), findsOneWidget);

      repository.loadError = null;
      await tester.tap(find.byKey(const Key('retry-button')));
      await tester.pumpAndSettle();

      expect(find.text('Tugas pulih'), findsOneWidget);
      expect(find.byKey(const Key('retry-button')), findsNothing);
    });

    testWidgets('menambah tugas valid lewat dialog', (tester) async {
      final repository = FakeTaskRepository(
        tasks: const [Task(id: 't1', title: 'Review modul testing')],
      );
      await pumpTaskApp(tester, repository);

      await openAddDialogAndType(tester, '  Jalankan integration test  ');
      await tester.tap(find.byKey(const Key('save-task-button')));
      await tester.pumpAndSettle();

      expect(find.text('Jalankan integration test'), findsOneWidget);
      expect(repository.savedTasks.single.title, 'Jalankan integration test');
      expect(find.text('0 dari 2 selesai'), findsOneWidget);
      expect(find.text('Tugas baru ditambahkan ke papan.'), findsOneWidget);
    });

    testWidgets('menolak judul kosong tanpa memanggil repository', (
      tester,
    ) async {
      final repository = FakeTaskRepository();
      await pumpTaskApp(tester, repository);

      await tester.tap(find.byKey(const Key('add-task-fab')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('save-task-button')));
      await tester.pumpAndSettle();

      expect(find.text('Judul tugas tidak boleh kosong.'), findsOneWidget);
      expect(find.byKey(const Key('task-title-field')), findsOneWidget);
      expect(repository.savedTasks, isEmpty);
    });

    testWidgets('menampilkan pesan duplikat di dalam dialog', (tester) async {
      final repository = FakeTaskRepository(
        tasks: const [Task(id: 't1', title: 'Baca materi')],
      );
      await pumpTaskApp(tester, repository);

      await openAddDialogAndType(tester, 'baca MATERI');
      await tester.tap(find.byKey(const Key('save-task-button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('dialog-error')), findsOneWidget);
      expect(find.textContaining('sudah ada'), findsOneWidget);
      expect(find.byKey(const Key('task-title-field')), findsOneWidget);
      expect(repository.savedTasks, isEmpty);
    });

    testWidgets('menyaring tugas selesai dan aktif lewat segmented button', (
      tester,
    ) async {
      final repository = FakeTaskRepository(
        tasks: const [
          Task(id: 't1', title: 'Review modul testing'),
          Task(id: 't2', title: 'Tulis unit test', isDone: true),
        ],
      );
      await pumpTaskApp(tester, repository);

      await tester.tap(find.text('Selesai'));
      await tester.pumpAndSettle();
      expect(find.text('Tulis unit test'), findsOneWidget);
      expect(find.text('Review modul testing'), findsNothing);

      await tester.tap(find.text('Aktif'));
      await tester.pumpAndSettle();
      expect(find.text('Review modul testing'), findsOneWidget);
      expect(find.text('Tulis unit test'), findsNothing);
    });

    testWidgets('mencentang tugas memperbarui progres', (tester) async {
      final repository = FakeTaskRepository(
        tasks: const [
          Task(id: 't1', title: 'Review modul testing'),
          Task(id: 't2', title: 'Tulis unit test', isDone: true),
        ],
      );
      await pumpTaskApp(tester, repository);

      await tester.tap(find.byKey(const Key('task-checkbox-t1')));
      await tester.pumpAndSettle();

      expect(find.text('2 dari 2 selesai'), findsOneWidget);
      expect(repository.tasks.first.isDone, isTrue);
    });

    testWidgets('menghapus tugas lewat tombol hapus', (tester) async {
      final repository = FakeTaskRepository(
        tasks: const [
          Task(id: 't1', title: 'Review modul testing'),
          Task(id: 't2', title: 'Tulis unit test'),
        ],
      );
      await pumpTaskApp(tester, repository);

      await tester.tap(find.byKey(const Key('task-delete-t1')));
      await tester.pumpAndSettle();

      expect(find.text('Review modul testing'), findsNothing);
      expect(repository.deletedIds, ['t1']);
      expect(
        find.text('Tugas "Review modul testing" dihapus.'),
        findsOneWidget,
      );
    });

    testWidgets('menyimpan kategori yang dipilih pada dialog', (tester) async {
      final repository = FakeTaskRepository();
      await pumpTaskApp(tester, repository);

      await openAddDialogAndType(tester, 'Siapkan demo');
      await tester.tap(find.byKey(const Key('task-category-proyek')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('save-task-button')));
      await tester.pumpAndSettle();

      expect(repository.savedTasks.single.category, TaskCategory.proyek);
      expect(find.text('Proyek'), findsOneWidget);
    });
  });
}
