# Checklist Review Minggu 8

Dokumen ini adalah catatan kerja review, bukan ringkasan pemasaran. Isinya
menunjukkan apa yang diperiksa, apa yang salah, apa yang diperbaiki, dan bukti
bahwa perbaikannya berjalan.

---

## 1. Audit riwayat sebelum perubahan

Dijalankan di root repository portfolio:

```text
$ git log --oneline -15
c6595d8 feat(week6): Campus Notify — autentikasi, keamanan token, dan FCM
ebac0a4 Tugas Week 7: Clean Architecture (refactor week5_offline_notes)
a555e3c Update README
622023f Update tugas Week 5 Local Storage and Offline First
c8f8e47 Update README
62276d8 Update tugas Week 4 Networking & REST API
f667595 Update tugas Week 4 Networking & REST API
d430597 Update README
0501410 Update README
18810d1 Update README
65700ab Update tugas Week 3 Navigation dan State Management
5ae018d Update README
957bfa2 delete
9b0522f update README
937dcd0 Update README

$ git branch -a
* main
  remotes/origin/HEAD -> origin/main
  remotes/origin/main

$ git status --short
?? 02-week-2-declarative-ui-responsive-design/responsive_dashboard/.dart_tool/
?? 02-week-2-declarative-ui-responsive-design/responsive_dashboard/build/
?? 03-week-3-navigation-state-management/week3_navigation/.dart_tool/
...
```

### Temuan audit

| # | Temuan | Bukti | Dampak | Tindakan |
|---|---|---|---|---|
| A1 | Tidak ada branch `develop`; semua commit langsung ke `main` | `git branch -a` hanya `main` | Tidak ada tempat integrasi; `main` tidak bisa dianggap selalu rilis | Buat `develop`, jadikan target PR |
| A2 | Pesan commit tidak menjelaskan perubahan | `Update README` muncul 6×; `delete`; `update README` | Sulit mencari penyebab regresi dan me-revert satu perubahan | Tulis ulang 3 contoh (bagian 3) |
| A3 | Banyak artefak build tidak terlacak | `.dart_tool/`, `build/`, `.idea/` di `git status` | Repo membengkak, review berisik | `.gitignore` per project + hanya `git add` folder yang relevan |
| A4 | Branch fitur tidak pernah ada | Hanya `main` di lokal dan remote | Review tidak punya unit perubahan yang kecil | Branch `chore/*`, `feat/*`, `docs/*` |
| A5 | Commit Week 7 mencampur refactor + dokumentasi | `ebac0a4 Tugas Week 7: ...` | Sulit memisahkan perubahan kode dan dokumen | Commit kode dan dokumen dipisah pada Week 8 |

Catatan: audit dilakukan **sebelum** branch Week 8 dibuat, sehingga temuan di
atas adalah kondisi nyata repository, bukan rekaan.

---

## 2. Branch kerja yang dibuat

```bash
git checkout -b develop
git checkout -b chore/week8-baseline
# commit setup, merge ke develop

git checkout develop
git checkout -b feat/notes-validation
# commit fitur kecil, merge ke develop

git checkout develop
git checkout -b docs/week8-review
# commit dokumentasi + CI, merge ke develop
```

Hasil akhir:

```text
$ git log --oneline --graph -6
*   <merge> Merge PR #3: docs(week8) checklist review dan bukti verifikasi
|\
| * <hash> docs(week8): checklist review, peta issue/PR, dan bukti verifikasi
|/
*   <merge> Merge PR #2: feat(notes) validasi judul kosong + test
|\
| * 95ca61a feat(notes): validasi judul kosong + test
|/
*   f4c852e Merge PR #1: chore(week8) bootstrap workspace review
|\
| * 0b47106 chore(week8): bootstrap workspace review dari project akhir Week 7
|/
* c6595d8 feat(week6): Campus Notify — autentikasi, keamanan token, dan FCM
```

`main` tidak menerima commit langsung selama proses ini. `develop` menjadi
target semua merge.

---

## 3. Tiga pesan commit lama yang ditulis ulang

| Sebelum | Sesudah | Alasan |
|---|---|---|
| `Update README` | `docs(readme): perjelas struktur portfolio dan tautan mingguan` | Menyebut jenis perubahan dan cakupannya; pembaca tahu apa yang berubah tanpa membuka diff |
| `Tugas Week 7: Clean Architecture (refactor week5_offline_notes)` | `refactor(notes): pisahkan domain, data, presentation + 27 test` | Menyebut layer yang dipisah dan bukti test; kata “Tugas” tidak memberi informasi teknis |
| `Update tugas Week 4 Networking & REST API` | `feat(api): tambah daftar posts dengan loading, error, dan retry` | Menyebut fitur dan state yang ditangani, bukan nama minggu |

Aturan yang dipakai: `tipe(scope): deskripsi singkat`, satu commit = satu
perubahan logis yang bisa di-revert.

---

## 4. Checklist PR siap review

| Kriteria | PR #1 | PR #2 | PR #3 |
|---|---|---|---|
| Judul satu tujuan | Ya | Ya | Ya |
| Isi: masalah -> solusi -> cara uji | Ya | Ya | Ya |
| Ukuran perubahan | Bootstrap mekanis (dikecualikan dari batas 300 baris) | **69 baris** | Dokumentasi/CI |
| `flutter analyze` bersih | Ya | Ya | Ya |
| `dart format` rapi | Ya | Ya | Ya |
| `flutter test` hijau | Ya | **32 test** | Ya |
| Screenshot | Tidak perlu (setup) | **Ya** | Tidak perlu |
| Issue tertutup | #1 | #2 | #3 |

---

## 5. Komentar review dan tindak lanjut

| # | Komentar reviewer | Level | Tindak lanjut | Bukti |
|---|---|---|---|---|
| R1 | “Judul kosong hanya `return`; pengguna menekan Simpan dan tidak tahu apa yang salah.” | **Request changes** | Tambah `errorText` dari validator | `screenshots/03_validation_error.png` |
| R2 | “Validasi menempel di widget; tidak bisa diuji tanpa `pumpWidget`.” | Saran | Ekstrak ke `lib/core/note_validator.dart` | `test/note_validator_test.dart` |
| R3 | “Kasus spasi-only dan batas panjang belum diuji.” | Saran | Tambah 5 test, termasuk tepat 80 karakter | `flutter test` +32 |
| R4 | “Pesan error harus hilang saat pengguna mengetik.” | Saran | `onChanged` membersihkan `_titleError` | Kode dialog |
| R5 | “Ganti nama file jadi `note_validation_service.dart`.” | Nitpick | **Ditolak**; nama `note_validator.dart` sudah menjelaskan fungsi murni | Catatan di `ai-review-vs-keputusan.md` |

Keputusan akhir: **Approve** setelah R1–R4 diterapkan dan mesin hijau.

---

## 6. Tiga pemeriksaan mesin

Dijalankan dari `08-week-8-mid-project-review/`:

```text
$ flutter analyze
No issues found! (ran in 42.5s)

$ dart format --output=none --set-exit-if-changed .
Formatted 44 files (0 changed) in 0.53 seconds.

$ flutter test
00:09 +32: All tests passed!
```

Keluaran lengkap: [`verification/`](verification/).

### Grep sterilitas dependency rule

```text
GREP 1 presentation steril dari akses data mentah   -> (NOL HASIL) - lolos
GREP 2 domain & core steril dari framework/package  -> (NOL HASIL) - lolos
GREP 3 UI tidak menginstansiasi repository/Dio      -> (NOL HASIL) - lolos
```

Keluaran lengkap: [`verification/grep_sterilitas.txt`](verification/grep_sterilitas.txt).

---

## 7. Penilaian kesiapan tengah semester

| Butir penilaian | Status | Catatan |
|---|---|---|
| Struktur feature-first terbukti | Lulus | `notes`, `posts`, `settings` punya domain + data + presentation sendiri |
| Dependency rule | Lulus | Tiga grep nol hasil; `core` dan `domain` tanpa Flutter/Dio/SQLite |
| `flutter analyze` | Lulus | No issues found |
| `dart format` | Lulus | 0 changed |
| `flutter test` | Lulus | 32 test |
| PR kecil + commit jelas | Lulus | PR #2 = 69 baris; Conventional Commits |
| README + screenshot + cara menjalankan | Lulus | README + 8 screenshot layout mobile |
| Komentar review ditindaklanjuti | Lulus | R1–R4 diterapkan; R5 ditolak dengan alasan |
| CI menolak PR kotor | Lulus | `.github/workflows/ci.yml` |

**Kesimpulan:** fondasi paruh semester siap dilanjutkan. Yang belum ada bukan
cacat tersembunyi, melainkan fitur paruh kedua yang memang di luar lingkup
Week 8.
