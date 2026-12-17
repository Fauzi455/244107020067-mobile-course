import 'package:flutter/foundation.dart';

import '../../core/task_failure.dart';
import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../../domain/usecases/add_task.dart';
import '../../domain/usecases/delete_task.dart';
import '../../domain/usecases/get_tasks.dart';
import '../../domain/usecases/toggle_task.dart';

/// Pilihan filter daftar tugas.
enum TaskFilter {
  all('Semua'),
  active('Aktif'),
  done('Selesai');

  const TaskFilter(this.label);

  final String label;
}

/// Snapshot keadaan layar tugas.
///
/// Seluruh nilai turunan (jumlah selesai, progres, daftar yang terlihat)
/// dihitung di sini agar widget hanya merender dan pengujian dapat memeriksa
/// satu objek state.
@immutable
class TasksState {
  const TasksState({
    this.isLoading = true,
    this.tasks = const <Task>[],
    this.errorMessage,
    this.filter = TaskFilter.all,
  });

  final bool isLoading;
  final List<Task> tasks;
  final String? errorMessage;
  final TaskFilter filter;

  bool get hasError => errorMessage != null;

  int get totalCount => tasks.length;

  int get doneCount => tasks.where((task) => task.isDone).length;

  double get progress => totalCount == 0 ? 0 : doneCount / totalCount;

  /// Tugas yang lolos filter aktif.
  List<Task> get visibleTasks => switch (filter) {
    TaskFilter.all => tasks,
    TaskFilter.active =>
      tasks.where((task) => !task.isDone).toList(growable: false),
    TaskFilter.done =>
      tasks.where((task) => task.isDone).toList(growable: false),
  };

  TasksState copyWith({
    bool? isLoading,
    List<Task>? tasks,
    String? errorMessage,
    bool clearError = false,
    TaskFilter? filter,
  }) {
    return TasksState(
      isLoading: isLoading ?? this.isLoading,
      tasks: tasks ?? this.tasks,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      filter: filter ?? this.filter,
    );
  }
}

/// Pengendali layar tugas: memuat data, menambah, membalik status, menghapus,
/// dan mengganti filter.
///
/// Mewarisi [ChangeNotifier] supaya widget tidak perlu menyimpan logika. Pada
/// pengujian, kelas ini dapat diuji tanpa merender UI sama sekali.
class TasksController extends ChangeNotifier {
  TasksController(TaskRepository repository, {DateTime Function()? clock})
    : _getTasks = GetTasks(repository),
      _addTask = AddTask(repository, clock: clock),
      _toggleTask = ToggleTask(repository),
      _deleteTask = DeleteTask(repository);

  final GetTasks _getTasks;
  final AddTask _addTask;
  final ToggleTask _toggleTask;
  final DeleteTask _deleteTask;

  TasksState _state = const TasksState();

  TasksState get state => _state;

  /// Memuat ulang daftar dari repository.
  Future<void> load() async {
    _state = _state.copyWith(isLoading: true, clearError: true);
    notifyListeners();

    try {
      final tasks = await _getTasks();
      _state = _state.copyWith(
        isLoading: false,
        tasks: tasks,
        clearError: true,
      );
    } catch (_) {
      _state = _state.copyWith(
        isLoading: false,
        errorMessage:
            'Daftar tugas gagal dimuat. Periksa koneksi lalu coba lagi.',
      );
    }
    notifyListeners();
  }

  /// Menambah tugas baru.
  ///
  /// Mengembalikan pesan kesalahan untuk ditampilkan pada dialog, atau `null`
  /// jika berhasil. Kesalahan validasi dan duplikat tidak mengubah daftar.
  Future<String?> add({
    required String title,
    required TaskCategory category,
  }) async {
    try {
      final task = await _addTask(title: title, category: category);
      _state = _state.copyWith(tasks: [..._state.tasks, task]);
      notifyListeners();
      return null;
    } on TaskFailure catch (failure) {
      return failure.message;
    } catch (_) {
      return 'Tugas gagal disimpan. Coba lagi.';
    }
  }

  /// Membalik status selesai. Mengembalikan `false` bila penyimpanan gagal.
  Future<bool> toggle(Task task) async {
    try {
      final updated = await _toggleTask(task);
      _state = _state.copyWith(
        tasks: [
          for (final item in _state.tasks)
            if (item.id == updated.id) updated else item,
        ],
      );
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Menghapus tugas. Mengembalikan `false` bila penyimpanan gagal.
  Future<bool> remove(Task task) async {
    try {
      await _deleteTask(task.id);
      _state = _state.copyWith(
        tasks: _state.tasks
            .where((item) => item.id != task.id)
            .toList(growable: false),
      );
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Mengganti filter tampilan tanpa menyentuh repository.
  void setFilter(TaskFilter filter) {
    if (_state.filter == filter) return;
    _state = _state.copyWith(filter: filter);
    notifyListeners();
  }
}
