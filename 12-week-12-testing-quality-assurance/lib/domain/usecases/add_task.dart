import '../../core/task_failure.dart';
import '../../core/task_title.dart';
import '../entities/task.dart';
import '../repositories/task_repository.dart';

/// Use case: validasi lalu simpan tugas baru.
///
/// Aturan yang dijaga di sini:
/// 1. judul dipangkas spasi tepi sebelum disimpan,
/// 2. judul kosong / hanya spasi ditolak,
/// 3. judul melebihi [taskTitleMaxLength] ditolak,
/// 4. judul yang sama (tanpa membedakan huruf besar/kecil) ditolak.
///
/// [clock] dapat diganti pada pengujian agar id tugas deterministik.
class AddTask {
  AddTask(this._repository, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final TaskRepository _repository;
  final DateTime Function() _clock;

  Future<Task> call({
    required String title,
    required TaskCategory category,
  }) async {
    final trimmed = title.trim();
    final validationError = validateTaskTitle(trimmed);
    if (validationError != null) {
      throw TaskValidationException(validationError);
    }

    final existing = await _repository.getTasks();
    final duplicate = existing.any(
      (task) => task.title.toLowerCase() == trimmed.toLowerCase(),
    );
    if (duplicate) {
      throw DuplicateTaskException('Tugas "$trimmed" sudah ada di papan.');
    }

    final task = Task(
      id: 'task-${_clock().microsecondsSinceEpoch}',
      title: trimmed,
      category: category,
    );
    await _repository.save(task);
    return task;
  }
}
