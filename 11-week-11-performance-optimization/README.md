# Week 11 — Performance Optimization

## Hasil pengukuran

| Metrik | Sebelum | Sesudah | Perubahan |
|---|---:|---:|---:|
| `build` rata-rata | 33,26 ms | 13,49 ms | −59,4% |
| `raster` rata-rata | 1,48 ms | 1,33 ms | −10,1% |
| `total` rata-rata | 39,66 ms | 17,28 ms | −56,4% |
| `total` p90 | 70,60 ms | 33,70 ms | −52,3% |
| Frame > 16,67 ms (jank) | 64,9% | 33,2% | −31,7 poin |


## Struktur

```
lib/
  core/frame_timing_recorder.dart      # perekam FrameTiming + statistik
  features/
    performance/presentation/pages/    # tab Performa (benchmark in-app)
    notes/                             # itemExtent, RepaintBoundary, select
    posts/                             # paginasi + cache-first
    assistant/                         # bubble chat ber-RepaintBoundary
docs/
  performance-findings.md              # Langkah 2: temuan masalah
  performance-report.md                # Langkah 1-5: metode & angka
  screenshots.md                       # prosedur pengambilan gambar
  verification/                        # analyze, format, test, memori
tool/
  screenshot_web.js                    # satu langkah per proses Chrome
  memory_probe.js                      # probe heap 5 siklus navigasi
  serve_web.js                         # server statis
```

## Pemetaan langkah modul

| Langkah modul | Output di repo |
|---|---|
| 1. Baseline profiling | `screenshots/before-profile.png`, `01_baseline_frame.png` |
| 2. Identifikasi masalah | `docs/performance-findings.md` |
| 3. Terapkan optimasi | 5 optimasi pada tabel di atas + 84 test |
| 4. Verifikasi profiling | `screenshots/after-profile.png`, `02_after_frame.png`, `03_perbandingan_metrics.png` |
| 5. Memory profiling | `tool/memory_probe.js`, `docs/verification/memory_probe.txt` |


## Menjalankan

```bash
flutter pub get
flutter run -d chrome          # atau perangkat/emulator
```

## Penggunaan AI

Sesuai kebijakan modul, AI dipakai untuk membaca angka profiling dan
mengusulkan kandidat optimasi. Setiap usulan diverifikasi dengan pengukuran
nyata sebelum diterima:

| Usulan AI | Keputusan | Alasan |
|---|---|---|
| Tambahkan `RepaintBoundary` di semua widget | Ditolak sebagian | Hanya dipasang per item daftar/bubble; boundary berlebihan menambah layer |
| Pakai `CachedNetworkImage` | Ditolak | Aplikasi tidak memuat gambar jaringan |
| `itemExtent` pada daftar | Diterima | Terbukti memangkas `build` dan menghilangkan pengukuran ulang |
| TTL cache 5 menit | Diterima | Mengurangi request berulang; diuji lewat `cache_freshness_test.dart` |
| `ListView.builder` untuk 600 baris | Diterima | Perbedaan before/after terlihat langsung di tab Performa |

## Batasan

- Pengukuran di web memakai mesin render berbeda dari Android/iOS. Angka
  absolut tidak bisa dipindah langsung, tetapi arah perbaikan konsisten.
- DevTools Flame Chart tidak dapat ditangkap sebagai PNG dari sesi otomatis;
  sebagai gantinya grafik `FrameTiming` dirender di dalam aplikasi sehingga
  bukti tetap berasal dari frame nyata.
- `raster` kecil karena beban utama benchmark ada di CPU build, bukan di
  penggambaran.
