// TEST USE CASE SearchNotes (domain murni) - bukti verifikasi fitur Week 9.
//
// Tidak ada SQLite, Dio, atau widget di file ini. Setiap test menyatakan satu
// aturan bisnis yang harus benar, termasuk kasus gagal yang membuktikan
// output awal AI (case-sensitive) memang salah.

import 'package:flutter_test/flutter_test.dart';
import 'package:week11_performance/features/notes/domain/entities/note.dart';
import 'package:week11_performance/features/notes/domain/usecases/search_notes.dart';

Note note(String title, {int id = 0}) =>
    Note(id: id, title: title, updatedAt: DateTime(2026, 11, 30, 9));

void main() {
  final notes = <Note>[
    note('Belanja mingguan', id: 1),
    note('Rencana refactor', id: 2),
    note('Catatan kuliah', id: 3),
    note('Catatan rapat', id: 4),
  ];

  group('filterNotesByTitle', () {
    test('query kosong mengembalikan semua catatan', () {
      expect(filterNotesByTitle(notes, ''), hasLength(4));
    });

    test('query hanya spasi diperlakukan sebagai kosong', () {
      expect(filterNotesByTitle(notes, '   '), hasLength(4));
    });

    test('filter abaikan huruf besar/kecil', () {
      expect(filterNotesByTitle(notes, 'belanja'), hasLength(1));
      expect(filterNotesByTitle(notes, 'BELANJA'), hasLength(1));
      expect(filterNotesByTitle(notes, 'BeLaNjA'), hasLength(1));
    });

    test('cocok pada sebagian judul dan mempertahankan urutan masukan', () {
      final result = filterNotesByTitle(notes, 'catatan');
      expect(result.map((n) => n.title), ['Catatan kuliah', 'Catatan rapat']);
    });

    test('query tak cocok mengembalikan daftar kosong', () {
      expect(filterNotesByTitle(notes, 'zzz-tak-ada'), isEmpty);
    });

    test('spasi di awal/akhir query tidak mengubah hasil', () {
      expect(
        filterNotesByTitle(notes, '  rencana  ').single.title,
        'Rencana refactor',
      );
    });

    test('use case hanya membaca judul, bukan isi catatan', () {
      final withBody = [
        Note(
          id: 9,
          title: 'Judul tanpa kata kunci',
          body: 'isi mengandung belanja',
          updatedAt: DateTime(2026, 11, 30),
        ),
      ];
      expect(const SearchNotes()(withBody, 'belanja'), isEmpty);
    });

    test('daftar masukan tidak dimutasi', () {
      final before = notes.map((n) => n.title).toList();
      filterNotesByTitle(notes, 'catatan');
      expect(notes.map((n) => n.title), before);
    });
  });
}
