import '../entities/task.dart';
import '../repositories/task_repository.dart';

/// Use case: balik status selesai/belum selesai sebuah tugas.
///
/// Tugas dikirim utuh ke repository sehingga sumber data tidak perlu tahu
/// cara membalik status; aturan itu tetap berada di lapisan domain.
class ToggleTask {
  const ToggleTask(this._repository);

  final TaskRepository _repository;

  Future<Task> call(Task task) async {
    final updated = task.copyWith(isDone: !task.isDone);
    await _repository.save(updated);
    return updated;
  }
}
