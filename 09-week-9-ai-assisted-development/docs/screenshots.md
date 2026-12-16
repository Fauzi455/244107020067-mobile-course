# Pengambilan Screenshot (Layout Mobile)

Semua gambar di `screenshots/` diambil dari aplikasi yang benar-benar berjalan.
Tidak ada mockup dan tidak ada gambar yang diedit.

| Parameter | Nilai |
|---|---|
| Viewport | 390 x 780 (rasio ponsel) |
| Device scale factor | 2 |
| Berkas keluaran | 780 x 1560 px |
| Mode | mobile + touch |
| Target | Chrome headless + Flutter web release |

## Mengapa browser?

Lingkungan pengerjaan tidak menyediakan emulator Android. Aplikasi dijalankan
di Chrome dengan viewport ponsel. SQLite tetap berjalan di web melalui
`sqflite_common_ffi_web` dan conditional import factory database. Jalur Android
tetap memakai `sqflite` native.

## Aturan satu per satu

Setiap screenshot diambil dalam **satu proses terpisah**:

1. Buka aplikasi.
2. Lakukan satu interaksi.
3. Ambil screenshot.
4. Tutup browser di blok `finally`.
5. Baru jalankan proses berikutnya.

Dengan cara ini tidak ada banyak Chrome yang menumpuk, setiap hasil bisa
diperiksa, dan langkah yang gagal tidak menghentikan langkah lain. Profil
browser dipakai ulang agar database SQLite (IndexedDB) konsisten; `FRESH=1`
menghapus profil untuk langkah yang butuh database kosong.

## Urutan pengambilan

| # | Step | Interaksi | Berkas |
|---|---|---|---|
| 1 | `empty` | buka aplikasi dengan database kosong | `01_catatan_kosong.png` |
| 2 | `list_seeded` | isi 4 catatan contoh | `02_daftar_catatan.png` |
| 3 | `search_results` | ketik `CATATAN` pada field pencarian | `03_hasil_pencarian.png` |
| 4 | `search_no_result` | ketik `zzz-tak-ada` | `04_pencarian_tidak_cocok.png` |
| 5 | `detail_from_search` | ketik `rencana`, ketuk hasil pertama | `05_detail_dari_pencarian.png` |
| 6 | `search_cleared` | ketik `catatan`, tekan ikon X | `06_pencarian_dihapus.png` |

Empat catatan contoh: `Belanja mingguan`, `Catatan kuliah`,
`Rencana refactor`, dan `Catatan rapat`. Dua judul mengandung kata "Catatan"
agar hasil pencarian `CATATAN` membuktikan pencocokan case-insensitive.

## Perintah

```bash
dart run sqflite_common_ffi_web:setup   # sekali saja
flutter build web --release

# terminal 1
node tool/serve_web.js build/web 8124

# terminal 2 - satu perintah, tunggu selesai, baru lanjut
FRESH=1 node tool/screenshot_web.js screenshots/01_catatan_kosong.png empty
FRESH=1 node tool/screenshot_web.js screenshots/02_daftar_catatan.png list_seeded
FRESH=1 node tool/screenshot_web.js screenshots/03_hasil_pencarian.png search_results
FRESH=1 node tool/screenshot_web.js screenshots/04_pencarian_tidak_cocok.png search_no_result
FRESH=1 node tool/screenshot_web.js screenshots/05_detail_dari_pencarian.png detail_from_search
FRESH=1 node tool/screenshot_web.js screenshots/06_pencarian_dihapus.png search_cleared
```

Jika port 8123 dipakai proses lain, gunakan port lain (contoh di atas 8124)
dan set `APP_URL=http://127.0.0.1:8124/` bila skrip dijalankan dari terminal
berbeda.

## Pemeriksaan hasil

Setiap berkas diperiksa manual:

- dimensi 780 x 1560 (viewport mobile, DPR 2);
- bukan layar putih atau halaman error;
- field pencarian, teks, dan tombol terlihat utuh;
- langkah 3 menunjukkan query `CATATAN` dan dua hasil (bukti case-insensitive);
- langkah 4 menunjukkan pesan "Tidak ada catatan yang cocok" beserta query.

Berkas yang tidak memenuhi kriteria diambil ulang, bukan dipakai.
