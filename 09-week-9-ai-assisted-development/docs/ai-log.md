# AI Log - Fitur Pencarian Judul Catatan (Week 9)

Dokumen ini menyimpan jejak kerja bersama AI coding assistant: prompt, konteks
yang ditempel, output awal, verifikasi, keputusan terima/tolak, dan bukti uji.
Prinsip yang dipegang: **klaim AI adalah hipotesis sampai ada bukti** berupa
`grep`, `flutter analyze` bersih, dan test hijau.

- Project: `week9_ai_notes` (lanjutan `week8_review_notes`)
- Fitur: pencarian judul catatan + empty state hasil pencarian
- Batas perubahan: satu fitur kecil, tanpa mengubah arsitektur
- Stack: Flutter, Riverpod 3.4.3, GoRouter 18.0.2, SQLite (sqflite), Dio

---

## 1. Prompt 5 slot

Prompt inti yang dipakai:

```text
Peran: senior Flutter developer yang disiplin Clean Architecture.
Konteks: project feature-first (presentation -> domain <- data), Riverpod 3,
SQLite + Dio. Fitur notes punya entity Note (id, title, body, updatedAt, dirty),
use case GetNotes/SyncNotes, dan NotesNotifier. Widget TIDAK boleh memanggil
repository atau SQLite. Versi package dari pubspec.yaml: flutter_riverpod
3.4.3, go_router 18.0.2, sqflite 2.4.4, dio 5.11.1.
Tugas: tambah pencarian JUDUL catatan di tab Catatan, lengkap dengan empty
state hasil pencarian. Query kosong = semua catatan. Pencocokan abaikan huruf
besar/kecil.
Batas: jangan ubah arsitektur, jangan pindahkan CRUD ke widget, maksimal 80
baris kode baru di luar test. Jangan sertakan token/secret.
Output: kode, minimal 2 test (sukses + gagal), dan cara uji manual.
```

Konteks yang ditempel ke AI (potongan, bukan seluruh repo):

- `lib/features/notes/domain/entities/note.dart`
- `lib/features/notes/presentation/providers/notes_providers.dart`
- `lib/features/notes/presentation/pages/notes_page.dart`
- isi `pubspec.yaml` (versi package)

Yang **tidak** ditempel: token, API key, password, isi database, atau seluruh
repository. Tidak ada secret di dokumen ini.

---

## 2. Output awal AI (mentah, tidak dipakai langsung)

Ringkasan output awal:

```dart
// 1) Filter ditulis langsung di widget
final hasil = notes.where((n) => n.title.contains(query)).toList();

// 2) Memanggil method yang tidak ada di project
final hasil2 = ref.read(notesControllerProvider).searchFuzzy(query);

// 3) Empty state hanya satu: "Belum ada catatan"
if (hasil.isEmpty) return const Text('Belum ada catatan');
```

Masalah yang terlihat saat dibaca baris per baris:

1. `contains(query)` **case-sensitive**. Query `belanja` tidak menemukan
   `Belanja mingguan`.
2. `searchFuzzy` dan `notesControllerProvider` **tidak ada** di codebase
   (halusinasi API).
3. Hasil pencarian kosong memakai pesan "Belum ada catatan", padahal data ada.
   Pengguna bisa mengira catatannya hilang.
4. Filter berada di widget, sehingga sulit diuji tanpa `pumpWidget`.

---

## 3. Verifikasi 6 langkah

| Langkah | Tindakan | Hasil |
|---|---|---|
| 1. Baca tiap baris | Menandai filter inline, method fiktif, empty state tunggal | 3 masalah ditemukan |
| 2. Cek import | `domain/usecases/search_notes.dart` hanya import entity | Lolos; `grep` domain steril tanpa Flutter/Dio/SQLite |
| 3. Cek API | `searchFuzzy`, `searchByTitle`, `notesController` dicari dengan `Select-String` | **NOL HASIL** (method fiktif) |
| 4. `flutter analyze` | Dijalankan setelah refactor | **No issues found!** |
| 5. Test | 8 unit test search + 2 widget test empty state | Merah lebih dulu, lalu **hijau** |
| 6. Uji manual | Query kosong, cocok, tak cocok, huruf besar, hapus query | Sesuai; bukti screenshot 01-06 |

### Bukti test merah (bug case-sensitive)

Sebelum diperbaiki, `test/search_notes_test.dart` dijalankan dan gagal:

```text
00:00 +2 -1: filter abaikan huruf besar/kecil [E]
  Expected: an object with length of <1>
    Actual: []
     Which: has length of <0>

00:00 +5 -3: Some tests failed.
```

Keluaran lengkap: [`verification/search_red.txt`](verification/search_red.txt).

### Setelah perbaikan

```text
00:00 +8: All tests passed!
```

Keluaran lengkap: [`verification/search_green.txt`](verification/search_green.txt).

### Bukti grep

```text
# Klaim API fiktif
Select-String lib -Pattern "searchFuzzy|searchByTitle|notesController"
(NOL HASIL) - method fiktif tidak ada di codebase

# Widget tidak menyentuh database/repository
Select-String presentation/pages + widgets -Pattern "package:sqflite|NotesLocalDataSource\(|NoteRepositoryImpl\(|openAppDb|noteRepositoryProvider"
(NOL HASIL) - widget hanya berbicara dengan provider/use case

# Domain murni
Select-String domain -Pattern "package:flutter|package:dio|package:sqflite"
(NOL HASIL) - domain steril
```

Keluaran lengkap: [`verification/grep_ai_claim.txt`](verification/grep_ai_claim.txt).

---

## 4. Perbaikan yang dilakukan

1. **Aturan pencarian dipindah ke domain.** Dibuat
   `lib/features/notes/domain/usecases/search_notes.dart` berisi fungsi murni
   `filterNotesByTitle`. Widget hanya memanggil provider.
2. **Case-insensitive.** Query dan judul di-`toLowerCase()` sebelum
   `contains`. Test merah di atas menjadi bukti bug lama.
3. **Dua empty state dibedakan.** `_EmptyNotes` untuk database kosong,
   `NotesSearchEmpty` untuk hasil pencarian kosong. Widget baru diuji langsung.
4. **Query disimpan di state Riverpod.** `SearchQueryNotifier` + provider
   turunan `filteredNotesProvider`; daftar penuh tetap tersedia untuk
   membedakan dua empty state.
5. **Method fiktif dihapus.** Tidak ada `searchFuzzy` atau akses repository
   dari widget.

---

## 5. Prompt review AI dan tabel keputusan

Prompt review yang dipakai:

```text
Review kode search Flutter ini sebagai senior dev.
Konteks: feature-first (presentation->domain<-data), Riverpod 3, SQLite + Dio.
Fokus: kebenaran, arsitektur, test. Abaikan style.
Beri 3 temuan + level blocker/saran + alasan.
```

| # | Temuan AI | Level | Keputusan | Alasan teknis dan bukti |
|---|---|---|---|---|
| F1 | Empty state hasil pencarian masih memakai "Belum ada catatan", sehingga data yang tersembunyi tampak hilang | Blocker | **Terima** | Diverifikasi dengan uji manual query `zzz-tak-ada`; data tetap 4 tetapi layar kosong. Diperbaiki dengan `NotesSearchEmpty` dan dibedakan dari database kosong. Bukti: `screenshots/04_pencarian_tidak_cocok.png` + 2 widget test |
| F2 | Filter sebaiknya tidak di widget; pindahkan ke use case domain murni | Saran | **Terima** | Sesuai dependency rule dan modul. Dibuat `SearchNotes`; domain lolos grep steril dan 8 test tanpa widget |
| F3 | Tambahkan `rxdart`/debounce 300 ms pada setiap ketikan | Saran | **Tolak** | Filter berjalan di memori atas daftar yang sudah dimuat, tanpa I/O per ketikan. Menambah dependensi dan kompleksitas state tanpa masalah terukur. Diuji dengan 4 catatan: hasil langsung tanpa lag |
| F4 | Pindahkan pencarian ke SQLite: `noteRepository.searchNotes(query)` dengan `LIKE` | Blocker (usulan) | **Tolak** | Melanggar pemisahan: aturan bisnis (trim, case-insensitive, urutan) akan terduplikasi di data layer, dan setiap ketikan memicu query DB. Method itu tidak ada di kontrak; grep `searchByTitle|searchNotes` nol hasil. Daftar sudah dimuat lewat `GetNotes` |
| F5 | Simpan query ke `SharedPreferences` agar bertahan setelah restart | Saran | **Tolak** | Query adalah state sesi UI, bukan preferensi. Jika dipersistensikan, pengguna membuka app dan melihat daftar terfilter tanpa sadar. Tidak ada kebutuhan produk untuk itu |
| F6 | Ganti `NotifierProvider` dengan `StateNotifierProvider` seperti contoh lama | Saran | **Tolak** | Project memakai Riverpod 3.4.3; `StateNotifier` adalah API lama dan tidak konsisten dengan provider lain. Tidak ada manfaat teknis, hanya menambah dua gaya state |

Kesimpulan: **3 temuan diterima** (F1, F2, dan bagian case-insensitive dari
output awal) dan **4 usulan ditolak** dengan alasan di atas.

---

## 6. Keputusan per file

| File | Keputusan | Catatan |
|---|---|---|
| `domain/usecases/search_notes.dart` | **Terima + refactor** | Output AI dipecah menjadi use case + fungsi murni; bug case-sensitive diperbaiki |
| `presentation/widgets/notes_search_field.dart` | **Terima + tulis ulang sebagian** | Controller dan sinkronisasi query ditulis manual agar tombol clear bekerja |
| `presentation/widgets/notes_search_empty.dart` | **Terima + refactor** | Dipisah dari halaman agar bisa diuji widget tanpa provider |
| `presentation/providers/notes_providers.dart` | **Terima sebagian** | Provider query + filtered list ditambahkan; wiring data tidak diubah |
| `presentation/pages/notes_page.dart` | **Terima + refactor** | Filter dihapus dari widget; hanya membaca provider dan memilih empty state |
| `test/search_notes_test.dart` | **Tulis manual** | 8 test, termasuk kasus gagal dan bukti input tidak dimutasi |
| `test/notes_search_empty_test.dart` | **Tulis manual** | 2 widget test untuk pesan dan callback |

---

## 7. Hasil pemeriksaan mesin

Dijalankan dari `09-week-9-ai-assisted-development/`:

```text
$ flutter analyze
No issues found! (ran in 10.1s)

$ dart format --output=none --set-exit-if-changed .
Formatted 49 files (0 changed) in 0.48 seconds.

$ flutter test
00:05 +42: All tests passed!
```

Keluaran mentah ada di [`verification/`](verification/).

---

## 8. Uji manual (3 query + screenshot)

| Query | Harapan | Hasil |
|---|---|---|
| kosong | semua catatan tampil | 4 catatan tampil |
| `CATATAN` | 2 catatan cocok, tanpa peduli huruf besar | `Catatan rapat`, `Catatan kuliah` |
| `zzz-tak-ada` | empty state hasil pencarian | pesan + tombol hapus |
| `rencana` lalu ketuk hasil | detail catatan terbuka | `Rencana refactor` |
| tombol X | query terhapus, semua catatan kembali | 4 catatan tampil |

Bukti visual: [`screenshots/`](../screenshots/), prosedur di
[`screenshots.md`](screenshots.md).

---

## 9. Refleksi

- **Halusinasi yang ditemukan:** `notesController.searchFuzzy(query)` dan
  `noteRepository.searchByTitle(query)`. Dibuktikan dengan `Select-String`
  (nol hasil) sebelum menulis kode pengganti.
- **Bug logika yang ditemukan:** filter `contains` tanpa `toLowerCase`.
  Dibuktikan dengan test merah `filter abaikan huruf besar/kecil`, bukan dengan
  menebak.
- **Prompt paling membantu:** prompt 5 slot yang menyebut batas arsitektur dan
  versi package. Menyebut "jangan panggil SQLite dari widget" mencegah output
  yang mencampur layer.
- **Refactor pada kode AI:** filter 1 baris di widget menjadi use case domain
  murni yang diuji 8 kasus.
- **Keputusan tersulit:** menolak pencarian di SQLite. Terlihat lebih
  "efisien", tetapi menduplikasi aturan bisnis dan memindahkan logika ke layer
  yang salah untuk ukuran data catatan lokal.
