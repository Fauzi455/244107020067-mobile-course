/// Kegagalan yang berasal dari aturan bisnis, bukan dari UI.
///
/// Dipisahkan dari `Exception` bawaan agar pemanggil dapat membedakan
/// kesalahan validasi (yang pesannya layak ditampilkan) dari kegagalan teknis
/// seperti penyimpanan yang tidak tersedia.
library;

/// Basis untuk kegagalan domain yang membawa pesan siap tampil.
abstract class TaskFailure implements Exception {
  const TaskFailure(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Judul tugas tidak memenuhi aturan [validateTaskTitle].
class TaskValidationException extends TaskFailure {
  const TaskValidationException(super.message);
}

/// Judul tugas sudah ada pada daftar (tidak membedakan huruf besar/kecil).
class DuplicateTaskException extends TaskFailure {
  const DuplicateTaskException(super.message);
}
