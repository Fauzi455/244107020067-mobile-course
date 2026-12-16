# Pengambilan Screenshot (Layout Mobile)

Screenshot di `screenshots/` diambil dari **aplikasi yang berjalan**, bukan
mockup, dengan viewport ponsel:

| Parameter | Nilai |
|---|---|
| Viewport | 390 × 780 (rasio ponsel) |
| Device scale factor | 2 -> berkas 780 × 1560 px |
| Mode | mobile + touch |
| Output | PNG |

---

## Mengapa browser?

Lingkungan tugas tidak menyediakan emulator Android. Aplikasi dijalankan di
Chrome dengan viewport ponsel. SQLite tetap bekerja di web melalui
`sqflite_common_ffi_web` dan factory database web yang dipilih lewat conditional
import. Jalur Android tetap memakai `sqflite` native.

---

## Aturan satu per satu

Setiap screenshot diambil dalam **satu proses terpisah**:

1. Buka aplikasi.
2. Lakukan satu interaksi.
3. Ambil screenshot.
4. **Tutup browser.**
5. Baru buka proses berikutnya.

Skrip `tool/screenshot_web.js` melakukan satu langkah per pemanggilan dan
menutup browser di blok `finally`. Dengan begitu tidak ada banyak Chrome yang
menumpuk dan setiap hasil bisa diperiksa sendiri-sendiri.

Database SQLite (IndexedDB) dan preferensi (localStorage) memakai profil browser
yang sama, sehingga langkah yang membutuhkan data tetap konsisten. Untuk hasil
deterministik, langkah yang menanam data menyiapkan catatannya sendiri.

---

## Urutan pengambilan

| # | Langkah | Interaksi | Hasil |
|---|---|---|---|
| 1 | `empty` | buka aplikasi, database kosong | `01_home_empty.png` |
| 2 | `add_dialog` | tekan FAB **Catatan** | `02_add_dialog.png` |
| 3 | `validation_error` | tekan **Simpan** tanpa judul | `03_validation_error.png` |
| 4 | `list_dirty` | isi 3 catatan | `04_notes_list.png` |
| 5 | `detail` | ketuk baris pertama | `05_note_detail.png` |
| 6 | `after_sync` | tekan ikon sinkron | `06_after_sync.png` |
| 7 | `settings` | tab **Pengaturan** | `07_settings.png` |
| 8 | `posts` | tab **Posts** | `08_posts_cache.png` |

---

## Perintah

```bash
dart run sqflite_common_ffi_web:setup     # sekali saja
flutter build web --release

# terminal 1
node tool/serve_web.js build/web 8123

# terminal 2 — satu perintah, tunggu selesai, baru lanjut
FRESH=1 node tool/screenshot_web.js screenshots/01_home_empty.png empty
FRESH=1 node tool/screenshot_web.js screenshots/02_add_dialog.png add_dialog
FRESH=1 node tool/screenshot_web.js screenshots/03_validation_error.png validation_error
FRESH=1 node tool/screenshot_web.js screenshots/04_notes_list.png list_dirty
FRESH=1 node tool/screenshot_web.js screenshots/05_note_detail.png detail
FRESH=1 node tool/screenshot_web.js screenshots/06_after_sync.png after_sync
FRESH=1 node tool/screenshot_web.js screenshots/07_settings.png settings
FRESH=1 node tool/screenshot_web.js screenshots/08_posts_cache.png posts
```

`FRESH=1` menghapus profil browser lebih dulu agar setiap langkah mulai dari
database kosong.

---

## Pemeriksaan hasil

Setiap berkas diperiksa:

- dimensi **780 × 1560** (viewport mobile, DPR 2);
- tidak ada layar putih / halaman error;
- teks dan tombol terlihat utuh;
- screenshot bukti PR menampilkan pesan validasi yang benar.

Berkas yang tidak memenuhi kriteria diambil ulang, bukan dipakai.
