# Week 8 — Mid Project Review & Code Review (Clean Notes)

## 1. Fitur utama (warisan akhir Week 7)

1. **CRUD catatan SQLite** dengan urutan `updated_at DESC`.
2. **Antrean sinkronisasi + dirty flag**; catatan hanya ditandai bersih setelah
   upload sukses.
3. **Cache-first posts**; cache tampil dulu, jaringan menyusul di background.
4. **Preferensi tema** (terang/gelap) dan waktu terakhir dibuka.
5. **Empat state UI**: loading, error + retry, empty, dan success.
6. **Simulasi offline deterministik** untuk demo tanpa bergantung Wi-Fi.
7. **Halaman detail `/note/:id`** yang membaca repository, bukan state halaman
   daftar.
8. **Failure ramah pengguna**; exception platform diterjemahkan di layer data.
9. **Validasi judul kosong** (perbaikan Week 8) di `core/note_validator.dart`,
   dipakai dialog dan diuji langsung.

---

## 2. Hasil screenshot (layout mobile)

| # | Layar | Berkas |
|---|---|---|
| 1 | Empty state | [`01_home_empty.png`](screenshots/01_home_empty.png) |
| 2 | Dialog catatan baru | [`02_add_dialog.png`](screenshots/02_add_dialog.png) |
| 3 | Validasi judul kosong (bukti PR) | [`03_validation_error.png`](screenshots/03_validation_error.png) |
| 4 | Daftar catatan, 3 antrean dirty | [`04_notes_list.png`](screenshots/04_notes_list.png) |
| 5 | Detail catatan `/note/:id` | [`05_note_detail.png`](screenshots/05_note_detail.png) |
| 6 | Setelah sinkronisasi | [`06_after_sync.png`](screenshots/06_after_sync.png) |
| 7 | Pengaturan + tema | [`07_settings.png`](screenshots/07_settings.png) |
| 8 | Posts cache-first | [`08_posts_cache.png`](screenshots/08_posts_cache.png) |

![Empty state](screenshots/01_home_empty.png)
![Dialog catatan baru](screenshots/02_add_dialog.png)
![Validasi judul kosong](screenshots/03_validation_error.png)
![Daftar catatan](screenshots/04_notes_list.png)
![Detail catatan](screenshots/05_note_detail.png)
![Setelah sinkronisasi](screenshots/06_after_sync.png)
![Pengaturan](screenshots/07_settings.png)
![Posts cache-first](screenshots/08_posts_cache.png)

---

## 3. Refleksi

1. **Beda LGTM buta dengan approve yang bertanggung jawab.**

   LGTM buta memindahkan risiko ke pengguna; approve yang bertanggung jawab berarti
   reviewer sudah checkout branch, menjalankan test, dan mencoba jalur gagal.
   Pada PR ini, approve diberikan setelah pesan error benar-benar muncul di
   layar dan test validator hijau.
   
2. **Kapan `request changes`, kapan sekadar saran.**

   Temuan yang membuat perilaku salah atau kehilangan umpan balik (judul kosong senyap) wajib
   `request changes`. Penamaan file dan preferensi gaya cukup saran, karena
   formatter/CI yang menjaga konsistensi.
   
3. **Bagian review AI yang ditolak.** AI menyarankan `Either`/`fpdart` dan use
   case `SaveNote` untuk satu aturan input.

   Itu menambah dependensi dan lapisan tanpa aturan bisnis; validator murni lebih jujur dan tetap bisa diuji.
   
4. **Satu perbaikan konkret.** Validasi judul kosong sekarang memberi pesan yang
   jelas dan memiliki 5 test.

   Dampaknya: pengguna tidak lagi menekan Simpan tanpa hasil, dan regresi aturan ini tertangkap sebelum review.

---

## 4. Checklist definisi selesai

- [x] Branch dari `develop`; `main` tidak disentuh langsung.
- [x] PR kecil satu tujuan; commit mengikuti Conventional Commits.
- [x] Minimal 3 komentar review bermakna ditindaklanjuti hingga approve.
- [x] `flutter analyze` bersih.
- [x] `dart format --set-exit-if-changed .` rapi.
- [x] `flutter test` hijau (32 test).
- [x] Tabel usulan AI vs keputusan final terdokumentasi.
- [x] README memuat status paruh semester, peta issue/PR, fitur, stack, cara
      menjalankan, dan screenshot.
- [x] CI menolak PR kotor.
