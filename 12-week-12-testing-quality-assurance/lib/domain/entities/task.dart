/// Entitas tugas pada Papan Tugas kampus.
///
/// Entity tidak mengetahui widget maupun sumber data. Perbandingan memakai
/// nilai seluruh field supaya pengujian dapat memeriksa hasil dengan `expect`
/// tanpa membandingkan referensi objek.
library;

/// Kategori tugas yang ditampilkan sebagai label pada kartu tugas.
enum TaskCategory {
  kuliah('Kuliah'),
  proyek('Proyek'),
  pribadi('Pribadi');

  const TaskCategory(this.label);

  /// Teks yang dilihat pengguna.
  final String label;

  /// Mengubah label kembali menjadi kategori; berguna saat data dibaca dari
  /// penyimpanan. Nilai yang tidak dikenal jatuh ke [TaskCategory.kuliah].
  static TaskCategory fromLabel(String label) {
    return TaskCategory.values.firstWhere(
      (category) => category.label.toLowerCase() == label.toLowerCase(),
      orElse: () => TaskCategory.kuliah,
    );
  }
}

/// Satu tugas beserta status penyelesaiannya.
class Task {
  const Task({
    required this.id,
    required this.title,
    this.category = TaskCategory.kuliah,
    this.isDone = false,
  });

  final String id;
  final String title;
  final TaskCategory category;
  final bool isDone;

  /// Salinan tugas dengan sebagian field diganti.
  Task copyWith({String? title, TaskCategory? category, bool? isDone}) {
    return Task(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      isDone: isDone ?? this.isDone,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Task &&
        other.id == id &&
        other.title == title &&
        other.category == category &&
        other.isDone == isDone;
  }

  @override
  int get hashCode => Object.hash(id, title, category, isDone);

  @override
  String toString() =>
      'Task(id: $id, title: $title, category: ${category.label}, '
      'isDone: $isDone)';
}
