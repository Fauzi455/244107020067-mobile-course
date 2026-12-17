/// Aturan bisnis untuk judul tugas.
///
/// Fungsi ini sengaja tidak bergantung pada widget, jaringan, atau penyimpanan
/// sehingga bisa diuji sebagai unit test murni (tanpa `pumpWidget`).
library;

/// Batas panjang judul yang diterima.
const int taskTitleMaxLength = 60;

/// Memvalidasi judul tugas.
///
/// Mengembalikan pesan kesalahan yang siap ditampilkan ke pengguna, atau
/// `null` jika judul valid. Spasi di awal dan akhir diabaikan sebelum aturan
/// lain diperiksa, sehingga `'   '` dianggap kosong.
String? validateTaskTitle(String value) {
  final trimmed = value.trim();

  if (trimmed.isEmpty) {
    return 'Judul tugas tidak boleh kosong.';
  }

  if (trimmed.length > taskTitleMaxLength) {
    return 'Judul tugas maksimal $taskTitleMaxLength karakter.';
  }

  return null;
}

/// `true` jika [value] lolos seluruh aturan [validateTaskTitle].
bool isValidTaskTitle(String value) => validateTaskTitle(value) == null;
