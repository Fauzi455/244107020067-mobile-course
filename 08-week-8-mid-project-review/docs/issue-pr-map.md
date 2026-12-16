# Peta Issue dan Pull Request

Satu issue = satu tujuan. Satu PR = satu unit review yang bisa selesai dalam
satu duduk. Branch pendek, hidup kurang dari tiga hari, dan selalu dari
`develop`.

---

## 1. Daftar issue

### Issue #1 — Siapkan workspace review Week 8

- **Label:** `chore`, `week-8`
- **Latar:** Project akhir Week 7 sudah jalan, tetapi folder Week 8 masih
  kosong. Review tidak bisa dimulai tanpa salinan yang bisa dijalankan.
- **Kriteria selesai:**
  - [x] Folder `08-week-8-mid-project-review/` berisi aplikasi yang bisa
        `flutter run`.
  - [x] Identitas package tidak lagi memakai nama Week 7.
  - [x] `flutter analyze`, `dart format`, dan `flutter test` hijau.
- **Ditutup oleh:** PR #1.

### Issue #2 — Catatan bisa disimpan tanpa judul

- **Label:** `bug`, `notes`, `week-8`
- **Latar:** Dialog editor melakukan `return` diam-diam saat judul kosong.
  Tidak ada pesan, tidak ada perubahan state. Pengguna mengira aplikasi hang.
- **Langkah reproduksi:**
  1. Buka tab **Catatan**.
  2. Tekan FAB **Catatan**.
  3. Kosongkan judul, tekan **Simpan**.
  4. Dialog tetap terbuka tanpa penjelasan.
- **Kriteria selesai:**
  - [x] Judul kosong / spasi-only ditolak dengan pesan.
  - [x] Judul lebih dari 80 karakter ditolak.
  - [x] Aturan dapat diuji tanpa widget.
  - [x] Pesan hilang saat pengguna mengetik.
- **Ditutup oleh:** PR #2.

### Issue #3 — Dokumentasi mid-review belum lengkap

- **Label:** `docs`, `ci`, `week-8`
- **Latar:** README masih ringkasan satu baris; belum ada checklist review,
  peta issue/PR, bukti mesin, maupun CI.
- **Kriteria selesai:**
  - [x] README memuat status paruh semester, fitur, stack, cara menjalankan,
        dan screenshot.
  - [x] `docs/review-checklist.md` memuat audit, commit sebelum/sesudah, dan
        kesiapan tengah semester.
  - [x] `docs/ai-review-vs-keputusan.md` memuat prompt, output awal, tabel
        keputusan, dan bukti.
  - [x] `.github/workflows/ci.yml` menolak PR kotor.
- **Ditutup oleh:** PR #3.

---

## 2. Daftar Pull Request

| PR | Branch -> target | Commit utama | Ukuran | Status | Merge |
|---|---|---|---|---|---|
| #1 | `chore/week8-baseline` -> `develop` | `0b47106 chore(week8): bootstrap workspace review dari project akhir Week 7` | Bootstrap mekanis | Merged | `f4c852e` |
| #2 | `feat/notes-validation` -> `develop` | `95ca61a feat(notes): validasi judul kosong + test` | **69 baris** | Merged setelah review | `2925a2e` |
| #3 | `docs/week8-review` -> `develop` | `docs(week8): checklist review, peta issue/PR, dan bukti verifikasi` | Dokumentasi + CI | Merged | lihat `git log --graph` |

Branch dihapus setelah merge agar daftar branch tetap pendek:

```text
$ git branch -d chore/week8-baseline
$ git branch -d feat/notes-validation
$ git branch -d docs/week8-review
```

---

## 3. Template PR #2 (dipakai apa adanya)

```markdown
## Judul
feat(notes): validasi judul kosong + test

## Masalah
Pengguna bisa menekan Simpan dengan judul kosong. Dialog hanya `return`
tanpa pesan, sehingga tidak jelas apakah aplikasi gagal atau hang.

## Solusi
- Tambah fungsi murni `validateNoteTitle` di `lib/core/note_validator.dart`.
- Dialog menampilkan `errorText` dan membersihkannya saat pengguna mengetik.
- Batasi judul maksimal 80 karakter agar tile tidak rusak.
- Tambah 5 unit test: kosong, spasi-only, normal, 81 karakter, tepat 80.

## Cara uji
1. Buka tab Catatan -> FAB Catatan.
2. Tekan Simpan tanpa judul -> muncul "Judul tidak boleh kosong."
3. Ketik judul -> pesan hilang -> Simpan berhasil.
4. `flutter test test/note_validator_test.dart`

## Screenshot
![Validasi judul](../screenshots/03_validation_error.png)

## Bukti mesin
- `flutter analyze` -> No issues found
- `dart format --set-exit-if-changed .` -> 0 changed
- `flutter test` -> 32 test lulus

Closes #2
```

---

## 4. Percakapan review PR #2

**Reviewer — R1 (request changes):**

> Judul kosong masih `return` tanpa umpan balik. Pengguna tidak tahu kenapa
> Simpan tidak bekerja. Ini blocker karena jalur gagal tidak terlihat.
>
> Usul: tampilkan `errorText` di field judul, dan pastikan pesan hilang saat
> pengguna mengetik.

**Author:**

> Diterima. `_save()` sekarang memanggil `validateNoteTitle`, menyimpan pesan
> di `_titleError`, dan `onChanged` menghapusnya. Screenshot
> `03_validation_error.png` diambil dari aplikasi yang berjalan.

**Reviewer — R2 (saran):**

> Validasi berada di widget, jadi test harus `pumpWidget`. Pindahkan aturan ke
> fungsi murni supaya bisa diuji cepat dan dipakai ulang.

**Author:**

> Diterima. Aturan pindah ke `lib/core/note_validator.dart`; widget hanya
> menampilkan hasil. Test ada di `test/note_validator_test.dart`.

**Reviewer — R3 (saran):**

> Test baru mencakup judul kosong. Tambahkan spasi-only dan batas panjang;
> keduanya jalur yang mudah lolos tanpa sadar.

**Author:**

> Diterima. Ada 5 test, termasuk 81 karakter ditolak dan tepat 80 diterima.

**Reviewer — R5 (nitpick):**

> Ganti nama file menjadi `note_validation_service.dart` agar terdengar
> “service”.

**Author:**

> Ditolak. Ini fungsi murni tanpa state atau dependensi; akhiran “service”
> menyesatkan. Nama `note_validator.dart` sudah menjelaskan perannya. Alasan
> dicatat di `docs/ai-review-vs-keputusan.md`.

**Reviewer:**

> Approve. Sudah checkout branch, jalankan test, dan coba jalur gagal secara
> manual. Mesin hijau.

---

## 5. Strategi merge

- PR #2 di-merge dengan **merge commit** (`--no-ff`) agar jejak review terlihat
  di graph dan commit fitur tidak hilang.
- Bila commit perantara berantakan, gunakan **squash merge**; pada PR ini commit
  sudah tunggal dan rapi, jadi tidak perlu.
- Branch dihapus setelah merge.
- `main` tidak disentuh; integrasi hanya lewat `develop`.

---

## 6. Catatan lingkungan

Lingkungan tugas ini tidak memiliki `gh` CLI maupun kredensial GitHub, sehingga
pembuatan issue/PR di remote tidak dapat dilakukan dari sini. Alur PR
direproduksi secara lokal: branch -> commit -> review -> merge commit ->
hapus branch. Semua bukti tetap dapat diverifikasi dengan:

```bash
git log --oneline --graph --all
git branch -a
```

Saat repository dipush, branch `develop` dan commit merge di atas sudah siap
dijadikan dasar PR di GitHub. Template PR dan percakapan review di dokumen ini
dapat disalin langsung ke PR sungguhan.
