# Output awal AI (sebelum diverifikasi)

Berikut keluaran AI apa adanya. Jangan menganggap semua temuan benar; kolom
keputusan ada di `../ai-review-vs-keputusan.md`.

---

## Temuan 1 — BLOCKER

**Judul:** Dialog menutup tanpa umpan balik saat judul kosong.

**Alasan:** `_save()` melakukan `return` ketika `title.isEmpty`. Tidak ada
perubahan state, tidak ada pesan. Pengguna tidak bisa membedakan “validasi
menolak” dari “aplikasi hang”.

**Usulan:**

```dart
if (title.isEmpty) {
  setState(() => _titleError = 'Judul tidak boleh kosong.');
  return;
}
```

---

## Temuan 2 — BLOCKER

**Judul:** Validasi hanya di UI; jalur lain masih bisa menyimpan judul kosong.

**Alasan:** `NotesNotifier.add()` dan `NoteRepositoryImpl.addNote()` menerima
`String` tanpa memeriksa isi. Kalau nanti ada pemanggil lain (deep link, import,
sync), aturan ini terlewati.

**Usulan:** buat use case `SaveNote` di domain, kembalikan
`Either<Failure, Note>` (tambahkan `fpdart`), dan panggil dari notifier.

```dart
class SaveNote {
  Future<Either<Failure, Note>> call(String title, String body) {
    if (title.trim().isEmpty) {
      return Left(LocalFailure('Judul tidak boleh kosong.'));
    }
    return _repository.addNote(title: title.trim(), body: body);
  }
}
```

---

## Temuan 3 — SARAN

**Judul:** Tidak ada batas panjang judul.

**Alasan:** Judul sangat panjang membuat `NoteTile` memotong teks dengan elipsis
dan mendorong badge keluar dari layar. Batas eksplisit juga mencegah data
sampah masuk database.

**Usulan:**

```dart
if (title.length > 80) {
  return 'Judul maksimal 80 karakter.';
}
```

---

## Temuan 4 — SARAN

**Judul:** Test belum mencakup spasi-only dan batas panjang.

**Alasan:** Test yang ada hanya `''`. String `'   '` lolos `isEmpty` bila tidak
di-trim, dan batas 80 tidak diuji sama sekali.

**Usulan:**

```dart
test('menolak judul yang hanya berisi spasi', () {
  expect(validateNoteTitle('   '), isNotNull);
});

test('menolak judul lebih dari 80 karakter', () {
  expect(validateNoteTitle('a' * 81), isNotNull);
});
```

---

## Temuan 5 — NITPICK

**Judul:** Nama file `note_validator.dart` kurang “enterprise”.

**Alasan:** Akhiran `-validator` terdengar seperti util, bukan layanan. Menurut
AI, nama yang lebih baik adalah `note_validation_service.dart`.

**Usulan:** rename file dan kelas menjadi `NoteValidationService`.

---

## Ringkasan AI

| # | Level | Ringkas |
|---|---|---|
| 1 | Blocker | Tidak ada pesan saat judul kosong |
| 2 | Blocker | Validasi hanya di UI; usul use case + Either |
| 3 | Saran | Tidak ada batas panjang |
| 4 | Saran | Test spasi-only dan batas belum ada |
| 5 | Nitpick | Rename file ke `note_validation_service.dart` |
