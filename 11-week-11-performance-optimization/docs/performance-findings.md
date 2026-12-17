# Temuan Profiling — Week 11

Dokumen ini mencatat apa yang **terukur** pada project Week 10 sebelum
optimasi, bukan dugaan. Titik ukur: build web release, viewport 390×780
(DPR 2), daftar 600 baris sintetis, skenario scroll turun 2,2 s lalu naik
1,2 s.

## Ringkasan angka baseline

Dari tab Performa mode **Sebelum** (`ListView(children: 600 item)`):

```
FRAME count=108 build=28.36ms raster=1.52ms total=34.13ms p90=68.70ms jank=71.3%
```

Arti angka ini: rata-rata satu frame butuh ~34 ms, lebih dari dua kali
anggaran 16,67 ms untuk 60 FPS. `build` mendominasi (28 ms), sedangkan
`raster` kecil. Jadi bottleneck ada di CPU pembangunan widget, bukan di
penggambaran.

## Temuan 1 — Daftar membangun semua item sekaligus

**Gejala.** Pada mode naif, `ListView(children: [...])` membuat 600 widget
sekaligus saat pertama dibangun. Flame chart menunjukkan satu frame awal yang
sangat panjang, lalu scroll relatif ringan karena semua item sudah ada di
pohon widget.

**Lokasi.** `lib/features/performance/presentation/pages/performance_page.dart`
(mode benchmark), dan pola serupa di `notes_page.dart` Week 10 yang memakai
`ListView.separated`.

**Dampak.** Waktu frame pertama tinggi; memori terpakai untuk semua item,
termasuk yang tidak terlihat. Ini masalah nyata pada daftar yang bisa tumbuh
(catatan pengguna, hasil pencarian).

**Perbaikan.** `ListView.builder` + `itemExtent` tetap:

```dart
ListView.builder(
  itemExtent: 64,
  itemCount: _rows.length,
  itemBuilder: (context, index) =>
      RepaintBoundary(child: _BenchmarkRow(data: _rows[index])),
)
```

`itemExtent` menghilangkan proses pengukuran tinggi per item saat scroll
(Flutter tidak perlu bertanya "setinggi apa anak ini?").

## Temuan 2 — Rebuild menjalar ke seluruh halaman

**Gejala.** Di `notes_page.dart` Week 10, `build()` membaca `dirtyCount` dan
`forceOffline` di level halaman:

```dart
final dirtyCount = ref.watch(dirtyCountProvider).value ?? 0;
final forceOffline = ref.watch(forceOfflineProvider);
```

Setiap kali jumlah catatan kotor berubah (mis. setelah sinkronisasi), seluruh
halaman — AppBar, field pencarian, dan daftar — ikut dibangun ulang, padahal
yang berubah hanya badge angka.

**Perbaikan.** Widget kecil terpisah + `select`:

```dart
final dirtyCount = ref.watch(
  dirtyCountProvider.select((value) => value.value ?? 0),
);
```

Sekarang hanya `_NotesStatusActions` yang rebuild. Efeknya terlihat di
Flame Chart sebagai frame-frame pendek saat sinkronisasi, bukan satu frame
panjang.

## Temuan 3 — Repaint satu item menular ke tetangga

**Gejala.** Tanpa `RepaintBoundary`, satu baris yang berubah (mis. ikon status
sinkron berkedip) membuat layer daftar di atasnya digambar ulang. Pada chat,
setiap pesan baru memaksa area daftar pesan ikut repaint.

**Perbaikan.** Isolasi per item:

- `NoteTile` → `RepaintBoundary(child: ListTile(...))`
- `PostTile` → idem
- `MessageBubble` → idem
- Baris benchmark → idem

**Catatan.** `RepaintBoundary` bukan obat mujarab; setiap boundary menambah
layer. Karena itu dipasang per item daftar/gelembung, bukan di setiap widget
kecil.

## Temuan 4 — Posts memuat semua data dan tidak berhenti meminta

**Gejala.** Week 10 memanggil `fetchPosts(limit: 20)` sekali lalu menampilkan
seluruh hasil. Tidak ada cara memuat lebih banyak, dan setiap kali tab dibuka
ulang, `refreshFromNetwork()` selalu menembak API meski cache baru berumur
beberapa detik. Di Flame Chart/Network hal ini terlihat sebagai request
berulang saat navigasi bolak-balik.

**Perbaikan.**

1. Paginasi: `GET /posts?_limit=10&_start=n` + infinite scroll 300 px dari
   bawah.
2. TTL cache 5 menit (`cache_freshness.dart`): refresh background hanya bila
   cache kosong atau lebih tua dari TTL. Pull-to-refresh tetap memaksa
   jaringan.

## Temuan 5 — Refresh berpotensi mengosongkan layar

**Gejala.** Pola `state = AsyncLoading()` saat refresh membuat daftar hilang
lalu muncul lagi — terasa "berkedip" dan memicu layout ulang besar.

**Perbaikan.** Stale-while-revalidate: cache tampil lebih dulu, data segar
menggantikan tanpa fase kosong. `RefreshIndicator` mempertahankan isi daftar
selama proses.

## Yang tidak menjadi masalah

- **Raster.** 1,5 ms jauh di bawah anggaran; tidak perlu `ShaderMask`/efek
  mahal untuk diperbaiki.
- **Memory leak.** Probe 5 siklus navigasi (`tool/memory_probe.js`)
  menunjukkan kenaikan yang melandai, bukan pertumbuhan linear. Lihat
  `docs/verification/memory_probe.txt`.
- **Gambar besar.** Aplikasi ini tidak memuat gambar jaringan, sehingga
  `CachedNetworkImage`/`memCacheWidth` tidak relevan untuk diterapkan.

## Prioritas perbaikan

| Prioritas | Temuan | Alasan |
|---|---|---|
| 1 | Daftar tanpa builder | Efek terbesar pada frame pertama dan memori |
| 2 | Rebuild seluruh halaman | Mudah diperbaiki, dampak jelas saat interaksi |
| 3 | Repaint tanpa isolasi | Murah diterapkan, mengurangi kerja GPU |
| 4 | Tanpa paginasi + TTL | Mengurangi beban jaringan dan jumlah item |
| 5 | Refresh mengosongkan layar | Murni UX, bukan bottleneck CPU |
