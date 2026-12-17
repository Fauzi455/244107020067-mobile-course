import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';

/// Implementasi repository di memori untuk demo aplikasi.
///
/// Data hilang saat aplikasi ditutup. Itu disengaja: fokus minggu ini adalah
/// pengujian perilaku, bukan penyimpanan permanen. Pengujian tidak memakai
/// kelas ini, melainkan fake repository di folder `test/support`.
class InMemoryTaskRepository implements TaskRepository {
  InMemoryTaskRepository({List<Task> initialTasks = const <Task>[]})
    : _tasks = List<Task>.of(initialTasks);

  /// Data contoh agar layar tidak kosong saat aplikasi pertama dibuka.
  factory InMemoryTaskRepository.seeded() {
    return InMemoryTaskRepository(
      initialTasks: const <Task>[
        Task(
          id: 'seed-1',
          title: 'Review modul Testing & QA',
          category: TaskCategory.proyek,
          isDone: true,
        ),
        Task(
          id: 'seed-2',
          title: 'Tulis unit test validasi judul',
          category: TaskCategory.kuliah,
          isDone: true,
        ),
        Task(
          id: 'seed-3',
          title: 'Jalankan widget test halaman tugas',
          category: TaskCategory.kuliah,
        ),
        Task(
          id: 'seed-4',
          title: 'Siapkan demo integration test',
          category: TaskCategory.pribadi,
        ),
      ],
    );
  }

  final List<Task> _tasks;

  @override
  Future<List<Task>> getTasks() async => List<Task>.unmodifiable(_tasks);

  @override
  Future<void> save(Task task) async {
    final index = _tasks.indexWhere((existing) => existing.id == task.id);
    if (index == -1) {
      _tasks.add(task);
    } else {
      _tasks[index] = task;
    }
  }

  @override
  Future<void> delete(String id) async {
    _tasks.removeWhere((task) => task.id == id);
  }
}
