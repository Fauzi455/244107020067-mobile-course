import '../entities/task.dart';
import '../repositories/task_repository.dart';

/// Use case: ambil seluruh tugas dari repository.
///
/// Use case dibuat tipis dengan sengaja. Tujuannya bukan menambah lapisan,
/// tetapi memberi satu titik yang mudah diganti fake pada pengujian dan
/// memisahkan UI dari detail sumber data.
class GetTasks {
  const GetTasks(this._repository);

  final TaskRepository _repository;

  Future<List<Task>> call() => _repository.getTasks();
}
