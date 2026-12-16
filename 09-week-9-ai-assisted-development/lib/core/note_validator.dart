// Validasi input catatan — fungsi murni, tanpa Flutter.
//
// Dipakai oleh presentation (dialog editor) dan diuji langsung di
// `test/note_validator_test.dart` tanpa perlu membuat widget.
//
// Kenapa bukan use case? Aturan ini tidak menyentuh repository dan hanya
// memeriksa satu nilai. Menaruhnya di `core/` membuatnya bisa dipakai ulang
// dan diuji cepat, tanpa menambah lapisan yang tidak punya aturan bisnis.

/// Panjang maksimum judul catatan.
const int maxNoteTitleLength = 80;

/// Mengembalikan pesan kesalahan bila [rawTitle] tidak valid, atau `null`
/// bila valid. Spasi di awal/akhir tidak dihitung sebagai isi.
String? validateNoteTitle(String rawTitle) {
  final title = rawTitle.trim();
  if (title.isEmpty) {
    return 'Judul tidak boleh kosong.';
  }
  if (title.length > maxNoteTitleLength) {
    return 'Judul maksimal $maxNoteTitleLength karakter.';
  }
  return null;
}
