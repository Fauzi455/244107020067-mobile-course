# Laporan Performa — Week 11

Laporan ini menjawab lima langkah praktikum: baseline, identifikasi,
optimasi, verifikasi, dan memory profiling. Semua angka berasal dari
`FrameTimingRecorder` (`lib/core/frame_timing_recorder.dart`) yang membaca
`SchedulerBinding.addTimingsCallback` — yaitu frame yang benar-benar
dijadwalkan Flutter, bukan stopwatch buatan sendiri.

## Metode

| Item | Nilai |
|---|---|
| Build | `flutter build web --release` |
| Viewport | 390×780, DPR 2 (layout mobile) |
| Beban | 600 baris sintetis, tinggi tetap 64 px |
| Skenario | scroll ke bawah 2,2 s (linear), lalu ke atas 1,2 s |
| Pengambilan | Puppeteer headless, satu proses per langkah |
| Statistik | rata-rata build/raster/total, p90 total, % frame > 16,67 ms |

`total` = `FrameTiming.totalSpan`, yaitu rentang dari awal build hingga frame
selesai di-raster. Ambang 60 FPS = 16,67 ms.

## Langkah 1 — Baseline

Mode **Sebelum** memakai `ListView(children: [...])`, tanpa `itemExtent`,
tanpa `RepaintBoundary` per baris:

```
FRAME count=108 build=28.36ms raster=1.52ms total=34.13ms p90=68.70ms jank=71.3%
```

Screenshot: `screenshots/before-profile.png` (identik dengan
`01_baseline_frame.png`).

## Langkah 2 — Identifikasi

Lima temuan lengkap ada di `docs/performance-findings.md`. Ringkasnya:
list tanpa builder, rebuild halaman akibat `watch` di level atas, repaint
tanpa isolasi, posts tanpa paginasi/TTL, dan refresh yang mengosongkan layar.

## Langkah 3 — Optimasi yang diterapkan

1. `ListView.builder` + `itemExtent` (catatan 92 px, posts 84 px, benchmark
   64 px).
2. `ref.watch(...select(...))` pada `_NotesStatusActions`.
3. `RepaintBoundary` per `NoteTile`, `PostTile`, `MessageBubble`, baris
   benchmark.
4. Paginasi `_limit`/`_start` + infinite scroll; `pageSize = 10`.
5. TTL cache 5 menit (`isCacheFresh`) sehingga navigasi berulang tidak
   memanggil API terus-menerus.

Tidak diterapkan: `CachedNetworkImage`, karena aplikasi tidak menampilkan
gambar jaringan. Menambahkannya hanya akan menjadi kode mati.

## Langkah 4 — Verifikasi

Kedua mode diukur berurutan dalam satu sesi (`FRESH=1`, profil Chrome baru)
supaya kondisi mesin setara:

```
Sebelum  FRAME count=94  build=33.26ms raster=1.48ms total=39.66ms p90=70.60ms jank=64.9%
Sesudah  FRAME count=199 build=13.49ms raster=1.33ms total=17.28ms p90=33.70ms jank=33.2%
```

| Metrik | Sebelum | Sesudah | Selisih |
|---|---:|---:|---:|
| build | 33,26 ms | 13,49 ms | −19,77 ms (−59,4%) |
| raster | 1,48 ms | 1,33 ms | −0,15 ms (−10,1%) |
| total | 39,66 ms | 17,28 ms | −22,38 ms (−56,4%) |
| p90 | 70,60 ms | 33,70 ms | −36,90 ms (−52,3%) |
| jank | 64,9% | 33,2% | −31,7 poin |

Screenshot: `screenshots/03_perbandingan_metrics.png` (kartu before/after di
dalam aplikasi), `screenshots/after-profile.png`, `02_after_frame.png`.

### Mengapa jumlah frame berbeda?

Mode sesudah menghasilkan lebih banyak frame dalam durasi scroll yang sama
(199 vs 94). Itu justru bukti tidak langsung bahwa frame lebih murah: animasi
yang sama dipecah menjadi lebih banyak frame pendek, bukan beberapa frame
panjang. Karena itu jank% harus dibaca bersama `total` dan `p90`, bukan
sendirian.

### Catatan variasi antar sesi

Pada pengukuran terpisah (sesi Chrome berbeda), jank% mode sesudah sempat
tercatat 73,2% — lebih tinggi dari baseline 71,3% — meski `total` dan `p90`
tetap turun. Penyebabnya: jumlah frame yang tertangkap berbeda (127 vs 108),
sehingga persentase bergeser. Inilah alasan laporan ini memakai pengukuran
berurutan dalam satu sesi sebagai angka utama, dan menyimpan angka mentah
apa adanya.

## Langkah 5 — Memory profiling

Alat: `tool/memory_probe.js`. Aplikasi dibuka, lalu 5 siklus
`Catatan → Posts → Catatan`. Setelah setiap siklus, heap dipaksa GC lewat
CDP (`HeapProfiler.collectGarbage`) lalu `performance.memory.usedJSHeapSize`
dibaca.

```
siklus 0: 23.35 MB
siklus 1: 24.30 MB
siklus 2: 24.73 MB
siklus 3: 24.86 MB
siklus 4: 24.97 MB
siklus 5: 25.16 MB
delta = +1.81 MB (+7.8%)
```

Dua kali dijalankan, hasil hampir identik (delta 1.81 dan 1.82 MB), jadi ini
perilaku yang dapat direproduksi, bukan kebetulan.

**Interpretasi.** Kenaikan terbesar terjadi pada siklus pertama (+0.95 MB),
lalu melandai (~0.13–0.21 MB per siklus). Pola ini konsisten dengan cache
provider yang terisi sekali (daftar posts, hasil query), bukan kebocoran yang
tumbuh linear. Tidak ada objek baru per navigasi yang tertahan.

**Pencegahan kebocoran yang sudah ada di kode:**

- `ScrollController` di `CachedPostsPage` dan `PerformancePage` di-`dispose()`
  beserta listener-nya.
- `TextEditingController` di `NotesSearchField` di-`dispose()`.
- `FrameTimingRecorder` melepas `addTimingsCallback` di `stop()`/`dispose()`.
- Stream/langganan tidak dibuat manual; Riverpod mengelola siklus hidup
  provider.

**Batasan.** `performance.memory` mengukur heap JavaScript (termasuk Dart
yang dikompilasi ke JS), bukan heap native Android/iOS. Untuk bukti di
perangkat, ulangi prosedur yang sama di DevTools tab Memory dengan heap
snapshot dan bandingkan jumlah instance `Post`/`Note` sebelum-sesudah
navigasi.

## Kesimpulan

- Bottleneck utama adalah CPU build, bukan raster.
- Tiga perbaikan dengan dampak terbesar: builder + `itemExtent`,
  `RepaintBoundary` per item, dan pemisahan rebuild dengan `select`.
- Paginasi + TTL mengurangi beban jaringan dan jumlah widget yang hidup.
- Semua klaim di atas dapat direproduksi dengan perintah di README.
