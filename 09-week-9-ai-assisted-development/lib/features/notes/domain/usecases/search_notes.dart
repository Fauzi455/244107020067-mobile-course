// USE CASE SearchNotes (Minggu 9 - fitur hasil AI yang diverifikasi).
//
// Aturan bisnis pencarian tinggal di sini, bukan di widget:
//   - query kosong / hanya spasi -> semua catatan dikembalikan;
//   - pencocokan judul TIDAK membedakan huruf besar/kecil;
//   - urutan hasil mengikuti urutan masukan (updated_at DESC dari repository);
//   - query yang tidak cocok mengembalikan daftar kosong (bukan error).
//
// File ini murni Dart: tanpa Flutter, Dio, atau SQLite. Karena itu ia bisa
// diuji dengan cepat lewat `flutter test` tanpa database maupun widget.
//
// Catatan proses: output awal AI memakai `contains(query)` apa adanya
// (case-sensitive). Test `filter abaikan huruf besar/kecil` gagal lebih dulu,
// lalu diperbaiki dengan `toLowerCase()`. Bukti ada di docs/verification/.

import '../entities/note.dart';

/// Kontrak use case yang dipanggil presentation lewat provider.
class SearchNotes {
  const SearchNotes();

  List<Note> call(List<Note> notes, String query) {
    return filterNotesByTitle(notes, query);
  }
}

/// Fungsi murni yang dapat diuji langsung tanpa membuat objek use case.
List<Note> filterNotesByTitle(List<Note> notes, String rawQuery) {
  final query = rawQuery.trim().toLowerCase();

  if (query.isEmpty) {
    return List<Note>.unmodifiable(notes);
  }

  return List<Note>.unmodifiable(
    notes.where((note) => note.title.toLowerCase().contains(query)),
  );
}
