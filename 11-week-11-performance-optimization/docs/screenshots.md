# Screenshot — Week 11

Semua gambar diambil dari **build web release** yang dirender pada viewport
layout mobile 390×780 dengan `deviceScaleFactor: 2`, sehingga berkas akhirnya
780×1560 piksel. Setiap langkah dijalankan sebagai proses Chrome baru
(buka → satu interaksi → screenshot → tutup), bukan satu sesi panjang, agar
state antar langkah tidak saling mempengaruhi.

## Berkas

| Berkas | Isi | Langkah modul |
|---|---|---|
| `before-profile.png` | Tab Performa, mode **Sebelum** selesai diukur: grafik frame + metrik baseline | Langkah 1 |
| `01_baseline_frame.png` | Salinan bukti baseline dengan penomoran urut | Langkah 1 |
| `after-profile.png` | Tab Performa, mode **Sesudah** selesai diukur | Langkah 4 |
| `02_after_frame.png` | Salinan bukti sesudah dengan penomoran urut | Langkah 4 |
| `03_perbandingan_metrics.png` | Kedua mode diukur berurutan; kartu `Before vs After` menampilkan selisih | Langkah 4 |
| `04_halaman_catatan.png` | Daftar catatan dengan `itemExtent`, `RepaintBoundary`, badge status | Optimasi daftar |
| `05_halaman_posts.png` | Posts cache-first + paginasi 10 item | Optimasi jaringan |
| `06_chat_asisten.png` | Chat asisten (bubble ber-`RepaintBoundary`) | Optimasi repaint |

`before-profile.png` dan `after-profile.png` adalah nama berkas yang diminta
modul; `01`/`02` adalah duplikatnya dengan penomoran agar urutan langkah jelas.

## Cara mereproduksi

```bash
flutter build web --release
node tool/serve_web.js build/web 8124      # terminal terpisah

# satu perintah = satu langkah = satu proses Chrome
$env:FRESH='1'; $env:APP_URL='http://127.0.0.1:8124/'
node tool/screenshot_web.js screenshots/before-profile.png perf_before
node tool/screenshot_web.js screenshots/after-profile.png  perf_after
node tool/screenshot_web.js screenshots/03_perbandingan_metrics.png perf_compare
node tool/screenshot_web.js screenshots/04_halaman_catatan.png notes_list
node tool/screenshot_web.js screenshots/05_halaman_posts.png posts_list
node tool/screenshot_web.js screenshots/06_chat_asisten.png assistant_local
```

`FRESH=1` menghapus profil Chrome sementara sehingga IndexedDB/localStorage
aplikasi kosong dan hasil antar langkah tidak tercampur.

## Catatan teknis

- Tab bawah memiliki 5 tujuan pada koordinat x = 39, 117, 195, 273, 351
  (y = 740) untuk viewport 390×780.
- Benchmark berjalan ±5,2 detik (400 ms tenang + 2,2 s scroll turun + 1,2 s
  naik + 300 ms), sehingga skrip menunggu 5,2 detik sebelum mengambil gambar.
- Angka `FRAME ...` yang tercetak di terminal saat screenshot diambil adalah
  angka yang sama dengan yang tampil di kartu metrik.
- Verifikasi dimensi:

```
01_baseline_frame.png       780x1560
02_after_frame.png          780x1560
03_perbandingan_metrics.png 780x1560
04_halaman_catatan.png      780x1560
05_halaman_posts.png        780x1560
06_chat_asisten.png         780x1560
after-profile.png           780x1560
before-profile.png          780x1560
```
