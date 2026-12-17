# Week 9 - AI-Assisted Development: Pencarian Judul Catatan

## 1. Fitur yang ditambahkan

1. **Pencarian judul** pada tab Catatan, langsung saat mengetik.
2. **Case-insensitive**: `CATATAN` menemukan `Catatan kuliah` dan
   `Catatan rapat`.
3. **Query kosong / spasi** mengembalikan semua catatan.
4. **Empty state berbeda** untuk database kosong ("Belum ada catatan") dan
   hasil pencarian kosong ("Tidak ada catatan yang cocok").
5. **Tombol hapus pencarian** di field dan di empty state.
6. **Detail catatan** tetap bisa dibuka dari hasil pencarian.
7. **Aturan pencarian murni** di domain, diuji tanpa database atau widget.

---

## 2. Screenshot (layout mobile)

Semua screenshot diambil dari aplikasi yang berjalan pada viewport **390 x 780**
(DPR 2, berkas **780 x 1560**), satu langkah per proses: buka -> satu interaksi
-> screenshot -> browser ditutup -> langkah berikutnya. Prosedur:
[`docs/screenshots.md`](docs/screenshots.md).

| # | Layar | Berkas |
|---|---|---|
| 1 | Database kosong + field pencarian | [`01_catatan_kosong.png`](screenshots/01_catatan_kosong.png) |
| 2 | Daftar 4 catatan | [`02_daftar_catatan.png`](screenshots/02_daftar_catatan.png) |
| 3 | Pencarian `CATATAN` (2 hasil, case-insensitive) | [`03_hasil_pencarian.png`](screenshots/03_hasil_pencarian.png) |
| 4 | Empty state hasil pencarian | [`04_pencarian_tidak_cocok.png`](screenshots/04_pencarian_tidak_cocok.png) |
| 5 | Detail catatan dari hasil pencarian | [`05_detail_dari_pencarian.png`](screenshots/05_detail_dari_pencarian.png) |
| 6 | Setelah pencarian dihapus | [`06_pencarian_dihapus.png`](screenshots/06_pencarian_dihapus.png) |

![Database kosong](screenshots/01_catatan_kosong.png)
![Daftar catatan](screenshots/02_daftar_catatan.png)
![Hasil pencarian](screenshots/03_hasil_pencarian.png)
![Pencarian tidak cocok](screenshots/04_pencarian_tidak_cocok.png)
![Detail dari pencarian](screenshots/05_detail_dari_pencarian.png)
![Setelah pencarian dihapus](screenshots/06_pencarian_dihapus.png)

---

## 3. Refleksi

1. **Halusinasi yang ditemukan:**


   method `searchFuzzy` dan `searchByTitle`. Cara membuktikan: `Select-String` nol hasil, bukan menebak dari nama method.
   
2. **Prompt paling membantu:**
  
  
   prompt 5 slot yang menyebut batas arsitektur, versi package, dan output test. Menyebut larangan akses SQLite dari widget membuat output lebih mudah diverifikasi.
   
3. **Refactor pada kode AI:**
  
   
    satu baris filter di widget menjadi use case domain murni dengan 8 test, lalu widget hanya membaca provider.
    
4. **Keputusan tersulit:**
  
  
   menolak pencarian di SQLite. Terlihat lebih cepat untuk data besar, tetapi untuk daftar catatan lokal yang sudah dimuat, memindahkan aturan ke SQL hanya menduplikasi logika dan melanggar layer.
   
5. **Yang saya ubah dari output AI:**
  
  
   membuang method fiktif, menormalkan huruf, memisahkan dua empty state, dan menghapus filter dari widget.

---

## 4. Checklist definisi selesai

- [x] Prompt 5 slot + konteks ada di `docs/ai-log.md`.
- [x] Output awal AI disimpan dan ditandai bagian yang ditolak.
- [x] Minimal 1 temuan AI terbukti benar (case-sensitive, empty state) lalu
      diperbaiki.
- [x] Minimal 1 temuan AI ditolak dengan alasan teknis (rxdart, SQLite search,
      SharedPreferences, StateNotifier).
- [x] `flutter analyze` bersih.
- [x] `dart format --set-exit-if-changed .` rapi.
- [x] `flutter test` hijau (42 test).
- [x] Filter/search berada di use case domain murni.
- [x] Tidak ada import lintas layer dari widget ke data.
- [x] Screenshot layout mobile diambil satu per satu, 780 x 1560.
- [x] README memuat fitur, prompt, stack, cara jalan, hasil, dan refleksi.

---
