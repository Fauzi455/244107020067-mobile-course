import 'package:flutter_test/flutter_test.dart';
import 'package:week12_testing/domain/entities/task.dart';
import 'package:week12_testing/presentation/controllers/tasks_controller.dart';

import '../support/fake_task_repository.dart';

void main() {
  late FakeTaskRepository repository;
  late TasksController controller;

  TasksController buildController() => TasksController(
    repository,
    clock: () => DateTime.fromMicrosecondsSinceEpoch(2000),
  );

  setUp(() {
    repository = FakeTaskRepository(
      tasks: const [
        Task(id: 't1', title: 'Review modul', category: TaskCategory.proyek),
        Task(
          id: 't2',
          title: 'Tulis unit test',
          category: TaskCategory.kuliah,
          isDone: true,
        ),
      ],
    );
    controller = buildController();
    addTearDown(controller.dispose);
  });

  group('load', () {
    test('memulai dengan state loading lalu mengisi daftar', () async {
      expect(controller.state.isLoading, isTrue);
      expect(controller.state.tasks, isEmpty);

      await controller.load();

      expect(controller.state.isLoading, isFalse);
      expect(controller.state.hasError, isFalse);
      expect(controller.state.tasks, hasLength(2));
      expect(controller.state.doneCount, 1);
      expect(controller.state.progress, 0.5);
    });

    test('menyimpan pesan error bila repository gagal', () async {
      repository.loadError = Exception('offline');

      await controller.load();

      expect(controller.state.isLoading, isFalse);
      expect(controller.state.hasError, isTrue);
      expect(controller.state.errorMessage, contains('gagal dimuat'));
      expect(controller.state.tasks, isEmpty);
    });

    test('dapat pulih setelah error saat dimuat ulang', () async {
      repository.loadError = Exception('offline');
      await controller.load();
      expect(controller.state.hasError, isTrue);

      repository.loadError = null;
      await controller.load();

      expect(controller.state.hasError, isFalse);
      expect(controller.state.tasks, hasLength(2));
      expect(repository.loadCalls, 2);
    });
  });

  group('add', () {
    test('menambahkan tugas valid ke akhir daftar', () async {
      await controller.load();

      final error = await controller.add(
        title: '  Jalankan integration test  ',
        category: TaskCategory.pribadi,
      );

      expect(error, isNull);
      expect(controller.state.tasks, hasLength(3));
      expect(controller.state.tasks.last.title, 'Jalankan integration test');
      expect(controller.state.tasks.last.category, TaskCategory.pribadi);
      expect(repository.savedTasks.single.id, 'task-2000');
    });

    test('mengembalikan pesan validasi dan tidak mengubah daftar', () async {
      await controller.load();

      final error = await controller.add(
        title: '   ',
        category: TaskCategory.kuliah,
      );

      expect(error, 'Judul tugas tidak boleh kosong.');
      expect(controller.state.tasks, hasLength(2));
      expect(repository.savedTasks, isEmpty);
    });

    test('mengembalikan pesan duplikat tanpa menambah tugas', () async {
      await controller.load();

      final error = await controller.add(
        title: 'review MODUL',
        category: TaskCategory.kuliah,
      );

      expect(error, contains('sudah ada'));
      expect(controller.state.tasks, hasLength(2));
      expect(repository.savedTasks, isEmpty);
    });

    test('mengembalikan pesan umum saat penyimpanan gagal', () async {
      await controller.load();
      repository.saveError = Exception('disk penuh');

      final error = await controller.add(
        title: 'Tugas baru',
        category: TaskCategory.kuliah,
      );

      expect(error, 'Tugas gagal disimpan. Coba lagi.');
      expect(controller.state.tasks, hasLength(2));
    });
  });

  group('toggle', () {
    test('membalik status dan memperbarui hitungan selesai', () async {
      await controller.load();
      final task = controller.state.tasks.first;

      final success = await controller.toggle(task);

      expect(success, isTrue);
      expect(controller.state.tasks.first.isDone, isTrue);
      expect(controller.state.doneCount, 2);
      expect(repository.tasks.first.isDone, isTrue);
    });

    test('mengembalikan false dan mempertahankan state saat gagal', () async {
      await controller.load();
      repository.saveError = Exception('gagal tulis');
      final task = controller.state.tasks.first;

      final success = await controller.toggle(task);

      expect(success, isFalse);
      expect(controller.state.tasks.first.isDone, isFalse);
    });
  });

  group('remove', () {
    test('menghapus tugas dari daftar dan repository', () async {
      await controller.load();

      final success = await controller.remove(controller.state.tasks.first);

      expect(success, isTrue);
      expect(controller.state.tasks, hasLength(1));
      expect(repository.deletedIds, ['t1']);
    });

    test('mengembalikan false saat penghapusan gagal', () async {
      await controller.load();
      repository.deleteError = Exception('gagal hapus');

      final success = await controller.remove(controller.state.tasks.first);

      expect(success, isFalse);
      expect(controller.state.tasks, hasLength(2));
    });
  });

  group('setFilter', () {
    test('menyaring tugas aktif dan selesai', () async {
      await controller.load();

      controller.setFilter(TaskFilter.done);
      expect(controller.state.visibleTasks.map((task) => task.id), ['t2']);

      controller.setFilter(TaskFilter.active);
      expect(controller.state.visibleTasks.map((task) => task.id), ['t1']);

      controller.setFilter(TaskFilter.all);
      expect(controller.state.visibleTasks, hasLength(2));
    });

    test('tidak memberi notifikasi bila filter sama', () async {
      await controller.load();
      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.setFilter(TaskFilter.all);

      expect(notifications, 0);
    });
  });
}
