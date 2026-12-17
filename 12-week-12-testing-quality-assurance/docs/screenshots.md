# Prosedur Screenshot

Semua tangkapan layar aplikasi diambil pada **layout mobile 390×780, DPR 2**
melalui Flutter web, karena mesin ini tidak memiliki emulator Android.
Satu langkah dijalankan oleh satu proses Chrome; browser ditutup sebelum
langkah berikutnya dimulai. Tujuannya agar tidak ada proses Chrome menumpuk
dan setiap gambar berasal dari keadaan aplikasi yang bersih.

## Prasyarat

```bash
cd 12-week-12-testing-quality-assurance
flutter build web --release
node tool/serve_web.js build/web 8130
```

`tool/` memakai `puppeteer-core` (tanpa mengunduh browser). Chrome yang dipakai
adalah Chrome yang sudah terpasang:

```
C:\Program Files (x86)\Google\Chrome\Application\chrome.exe
```

## Mengambil satu gambar

```bash
node tool/screenshot_web.js screenshots/01-papan-tugas.png board
```

Proses berjalan dengan urutan: buka aplikasi → lakukan satu interaksi →
simpan PNG → `browser.close()` pada blok `finally`.

| # | Berkas | Langkah (`step`) | Interaksi |
|:--:|---|---|---|
| 1 | `01-papan-tugas.png` | `board` | Tanpa interaksi, papan berisi 4 tugas contoh |
| 2 | `02-dialog-tambah-tugas.png` | `dialog` | Ketuk FAB, ketik judul |
| 3 | `03-validasi-judul-kosong.png` | `validation` | Ketuk FAB, langsung ketuk Simpan |
| 4 | `04-tugas-berhasil-ditambah.png` | `added` | Isi judul, Simpan (snackbar masih tampil) |
| 5 | `05-filter-selesai.png` | `filter_done` | Ketuk segmen **Selesai** |
| 6 | `06-tugas-ditandai-selesai.png` | `toggle` | Ketuk kartu tugas ketiga |
| 7 | `07-tugas-dihapus.png` | `delete` | Ketuk ikon hapus kartu ketiga |

Contoh menjalankan seluruhnya **satu per satu** (bukan paralel):

```bash
node tool/screenshot_web.js screenshots/01-papan-tugas.png board
node tool/screenshot_web.js screenshots/02-dialog-tambah-tugas.png dialog
node tool/screenshot_web.js screenshots/03-validasi-judul-kosong.png validation
node tool/screenshot_web.js screenshots/04-tugas-berhasil-ditambah.png added
node tool/screenshot_web.js screenshots/05-filter-selesai.png filter_done
node tool/screenshot_web.js screenshots/06-tugas-ditandai-selesai.png toggle
node tool/screenshot_web.js screenshots/07-tugas-dihapus.png delete
```

## Screenshot keluaran terminal

Gambar `08`–`11` bukan tangkapan layar desktop manual. Isinya adalah berkas
nyata di `docs/verification/` yang dirender ulang menjadi PNG bergaya terminal:

```bash
node tool/render_terminal.js docs/verification/analyze.txt screenshots/08-flutter-analyze.png
node tool/render_terminal.js docs/verification/test.txt screenshots/09-flutter-test.png
node tool/render_terminal.js docs/verification/coverage-summary.txt screenshots/10-ringkasan-coverage.png
node tool/render_terminal.js docs/verification/integration_test.txt screenshots/11-kendala-integration-test.png
```

Karena sumbernya berkas hasil perintah, gambar tidak dapat menampilkan hasil
yang berbeda dari isi `docs/verification/`.

## Catatan

- Koordinat tombol disimpan di bagian atas `tool/screenshot_web.js`. Bila tata
  letak berubah, perbarui konstanta `FAB`, `FILTER_DONE`, `TILE_3`, dan
  `DELETE_3`.
- Gambar berukuran 780×1560 piksel (DPR 2) agar teks tetap tajam saat
  diperkecil pada README.
