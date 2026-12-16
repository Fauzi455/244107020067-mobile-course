# Review AI vs Keputusan Final

AI adalah reviewer awal, bukan pengambil keputusan. Setiap temuan diperiksa
dengan grep, test, atau reproduksi manual sebelum diterapkan. Prompt dan output
awal disimpan di [`ai-review/`](ai-review/).

---

## 1. Tabel usulan vs keputusan

| # | Temuan AI | Level | Keputusan | Alasan teknis | Bukti |
|---|---|---|---|---|---|
| 1 | Judul kosong ditolak tanpa pesan | Blocker | **Diterima** | Jalur gagal tidak terlihat; pengguna berhak tahu alasan | `screenshots/03_validation_error.png` |
| 2 | Tambah use case `SaveNote` + `Either`/`fpdart` | Blocker | **Ditolak** | Satu aturan input murni tidak butuh use case; menambah dependensi dan lapisan tanpa aturan bisnis. Bertentangan dengan keputusan Week 7: use case hanya untuk orkestrasi | `grep -R "addNote(" lib` -> hanya notifier + dialog |
| 3 | Tidak ada batas panjang judul | Saran | **Diterima** | Judul panjang merusak layout tile; batas 80 karakter eksplisit dan teruji | `test/note_validator_test.dart` (81 ditolak, 80 diterima) |
| 4 | Test spasi-only dan batas panjang belum ada | Saran | **Diterima** | Spasi-only adalah jalur yang mudah lolos bila tidak di-trim | 5 test lulus |
| 5 | Rename ke `note_validation_service.dart` | Nitpick | **Ditolak** | Hanya preferensi nama; tidak mengubah perilaku. Formatter/CI yang menjaga gaya, bukan rename massal | `dart format` 0 changed |

Ringkasan: **3 diterima, 2 ditolak**. Tidak ada temuan yang diterapkan mentah.

---

## 2. Verifikasi tiap temuan

### Temuan 1 — benar, diterima

Sebelum perbaikan, kode dialog:

```dart
final title = _titleController.text.trim();
if (title.isEmpty) {
  return; // tidak ada pesan
}
```

Reproduksi manual: FAB -> kosongkan judul -> Simpan -> dialog tetap terbuka
tanpa teks bantuan. Setelah perbaikan, `errorText` menampilkan
**“Judul tidak boleh kosong.”** dan screenshot diambil dari aplikasi berjalan.

### Temuan 2 — klaim benar, solusi ditolak

Klaim “notifier/repository tidak memvalidasi” **benar**:

```text
$ grep -R "addNote(" lib
lib/features/notes/domain/repositories/note_repository.dart:  Future<...> addNote({
lib/features/notes/data/repositories/note_repository_impl.dart:  Future<...> addNote({
lib/features/notes/presentation/providers/notes_providers.dart:        .addNote(title: title, body: body);
```

Namun solusi `Either` + use case ditolak karena:

1. `fpdart` menambah dependensi hanya untuk satu aturan `if`.
2. Use case `SaveNote` tidak mengoordinasikan repository mana pun; ia hanya
   memanggil satu method. Itu lapisan tanpa nilai, persis yang ditolak pada
   review Week 7.
3. Validasi adalah aturan **input boundary**, bukan aturan persistensi.
   Repository tetap menjadi port “simpan apa yang diberikan”; pemanggil yang
   bertanggung jawab memberi input valid.
4. Saat ini hanya ada satu jalur input pengguna (dialog). Bila nanti ada
   import/sync tulis, validasi dapat dipakai ulang dari `core/note_validator.dart`
   tanpa mengubah kontrak repository.

Keputusan: ekstrak aturan ke fungsi murni (diterima), **tolak** `Either` dan use
case baru.

### Temuan 3 — benar, diterima

`NoteTile` memakai `maxLines: 1` + ellipsis; judul 200 karakter mendorong badge
dan tombol hapus. Batas 80 karakter ditambahkan di validator dan diuji pada
batas tepat 80/81.

### Temuan 4 — benar, diterima

Test awal hanya menguji `''`. `'   '` akan lolos bila tidak di-trim. Sekarang
ada test spasi-only, tab, judul normal, 81 karakter, dan tepat 80.

### Temuan 5 — nitpick, ditolak

Tidak ada bukti kerusakan perilaku. Rename file memicu churn di import dan
history tanpa manfaat. Nama `note_validator.dart` sudah tepat: fungsi murni,
tanpa state, tanpa dependensi.

---

## 3. Checklist verifikasi sebelum menerapkan saran AI

- [x] **Apakah temuan benar-benar ada?** Temuan 1, 3, 4 direproduksi; temuan 2
      dibuktikan dengan `grep`; temuan 5 hanya preferensi.
- [x] **Apakah usulan melanggar dependency rule?** Tidak ada yang mengimpor
      Flutter/Dio/SQLite ke `domain`/`core`. Temuan 2 ditolak karena
      over-engineering, bukan karena panah dependensi.
- [x] **Apakah AI hanya nitpick?** Temuan 5 ya; ditolak. Temuan 1–4 menyentuh
      perilaku atau test.
- [x] **Minimal 2 temuan terbukti benar dengan bukti.** Temuan 1, 3, 4.
- [x] **Minimal 1 temuan ditolak dengan alasan tertulis.** Temuan 2 dan 5.
- [x] **Keputusan final dan alasan teknis disimpan.** Dokumen ini + prompt +
      output awal.

---

## 4. Bukti mesin setelah keputusan diterapkan

```text
$ flutter analyze
No issues found!

$ dart format --output=none --set-exit-if-changed .
Formatted 44 files (0 changed)

$ flutter test
00:09 +32: All tests passed!
```

Keluaran mentah: [`verification/`](verification/). Jumlah test naik dari 27
(akhir Week 7) menjadi 32 setelah 5 test validator ditambahkan.

---

## 5. Yang tidak diambil dari AI

- Struktur `Either<Failure, T>`: tidak konsisten dengan record
  `({hasil, Failure? failure})` yang sudah dipakai seluruh project.
- Use case `SaveNote`: tidak ada aturan bisnis yang diorkestrasi.
- Rename “service”: kosmetik dan menyesatkan.

Yang diambil: keberadaan jalur gagal yang tidak terlihat, batas panjang, dan
kelengkapan test. Itu temuan yang bisa dibuktikan, bukan opini gaya.
