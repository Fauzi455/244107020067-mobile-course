import '../repositories/task_repository.dart';

/// Use case: hapus tugas berdasarkan id.
class DeleteTask {
  const DeleteTask(this._repository);

  final TaskRepository _repository;

  Future<void> call(String id) => _repository.delete(id);
}
