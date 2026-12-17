import 'dart:async';

import 'package:week12_testing/domain/entities/task.dart';
import 'package:week12_testing/domain/repositories/task_repository.dart';

/// Fake repository: implementasi sederhana yang perilakunya dikendalikan test.
///
/// Fake dipakai alih-alih API/SQLite sungguhan supaya pengujian cepat,
/// deterministik, dan dapat dipaksa gagal tanpa koneksi internet.
class FakeTaskRepository implements TaskRepository {
  FakeTaskRepository({
    List<Task> tasks = const <Task>[],
    this.loadError,
    this.saveError,
    this.deleteError,
    this.pendingLoad,
  }) : _tasks = List<Task>.of(tasks);

  final List<Task> _tasks;

  /// Bila diisi, [getTasks] menunggu completer ini selesai sebelum menjawab.
  /// Dipakai untuk memeriksa indikator loading.
  final Completer<void>? pendingLoad;

  /// Bila diisi, [getTasks] melempar error ini. Dapat diubah saat test
  /// berjalan untuk menguji tombol "Coba lagi".
  Object? loadError;
  Object? saveError;
  Object? deleteError;

  int loadCalls = 0;
  final List<Task> savedTasks = <Task>[];
  final List<String> deletedIds = <String>[];

  /// Salinan data yang saat ini "tersimpan" pada fake.
  List<Task> get tasks => List<Task>.unmodifiable(_tasks);

  @override
  Future<List<Task>> getTasks() async {
    loadCalls++;
    if (pendingLoad != null) {
      await pendingLoad!.future;
    }
    if (loadError != null) throw loadError!;
    return List<Task>.unmodifiable(_tasks);
  }

  @override
  Future<void> save(Task task) async {
    if (saveError != null) throw saveError!;
    savedTasks.add(task);
    final index = _tasks.indexWhere((existing) => existing.id == task.id);
    if (index == -1) {
      _tasks.add(task);
    } else {
      _tasks[index] = task;
    }
  }

  @override
  Future<void> delete(String id) async {
    if (deleteError != null) throw deleteError!;
    deletedIds.add(id);
    _tasks.removeWhere((task) => task.id == id);
  }
}
