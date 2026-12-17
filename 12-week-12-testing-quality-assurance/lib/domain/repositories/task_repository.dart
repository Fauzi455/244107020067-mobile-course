import '../entities/task.dart';

/// Kontrak sumber data tugas.
///
/// Lapisan presentasi hanya mengenal interface ini. Pada aplikasi nyata
/// implementasinya dapat berupa REST API atau SQLite; pada pengujian
/// implementasinya diganti fake yang perilakunya dikendalikan test.
abstract interface class TaskRepository {
  /// Mengambil seluruh tugas, terbaru di akhir daftar.
  Future<List<Task>> getTasks();

  /// Menyimpan tugas baru (insert) atau memperbarui tugas dengan id sama.
  Future<void> save(Task task);

  /// Menghapus tugas berdasarkan [id].
  Future<void> delete(String id);
}
