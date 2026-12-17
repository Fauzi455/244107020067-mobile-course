# Week 12 — Testing & Quality Assurance

| Ringkasan | Hasil |
|---|---|
| Unit + widget test | **56 tes, semuanya lulus** |
| Cakupan baris | **404/412 (98,06%)** dari `coverage/lcov.info` |
| `flutter analyze` | **No issues found** |
| `dart format` | 26 berkas diperiksa, **0 berubah** |
| Integration test | Berkas siap; tidak dapat dijalankan pada mesin ini (lihat [kendala](#kendala-integration-test)) |

<img src="screenshots/01-papan-tugas.png" width="300" alt="Papan Tugas">

## Apa yang dibangun

Satu fitur utama: **papan tugas kampus**. Fitur kecil ini dipilih karena
memiliki semua jenis perilaku yang diminta modul tanpa perlu jaringan:

| Bagian | Perilaku |
|---|---|
| Validasi judul | Kosong/spasi ditolak, maksimal 60 karakter, spasi tepi dipangkas |
| Aturan duplikat | Judul yang sama (tanpa membedakan kapital) ditolak |
| Sumber data | `TaskRepository` sebagai kontrak; implementasi demo di memori |
| State layar | Loading, data, error + coba lagi, filter Semua/Aktif/Selesai |
| Interaksi | Tambah lewat dialog, centang selesai, hapus, ganti filter |

## Struktur proyek

```
lib/
  core/
    task_title.dart                  # aturan validasi judul (fungsi murni)
    task_failure.dart                # kegagalan domain yang membawa pesan
  domain/
    entities/task.dart               # entity + copyWith + kesetaraan nilai
    repositories/task_repository.dart# kontrak sumber data
    usecases/                        # get_tasks, add_task, toggle_task, delete_task
  data/
    repositories/in_memory_task_repository.dart  # data demo (bukan untuk test)
  presentation/
    controllers/tasks_controller.dart# state + aksi layar
    pages/tasks_page.dart            # header, ringkasan, filter, daftar
    widgets/                         # task_tile, task_summary_card, add_task_dialog
  app.dart                           # tema + MaterialApp
  main.dart                          # composition root
test/
  core/ domain/ presentation/        # 56 tes
  support/fake_task_repository.dart  # fake + helper pump
integration_test/
  app_test.dart                      # alur utama di perangkat
docs/
  test-scenarios.md                  # perilaku, AAA, sebaran tes
  screenshots.md                     # prosedur satu-proses-satu-gambar
  verification/                      # keluaran nyata analyze/test/coverage/integrasi
coverage/
  lcov.info                          # hasil flutter test --coverage
tool/
  screenshot_web.js                  # screenshot mobile, satu langkah per proses
  render_terminal.js                 # keluaran .txt → PNG
  serve_web.js                       # server statis untuk build web
```

## Hasil pengujian

| Pemeriksaan | Perintah | Hasil |
|---|---|---|
| Analisis statis | `flutter analyze` | No issues found |
| Format | `dart format --output=none --set-exit-if-changed lib test integration_test` | 26 berkas, 0 berubah |
| Unit + widget | `flutter test` | 56 lulus |
| Cakupan | `flutter test --coverage` | 404/412 baris (98,06%) |
| Integrasi | `flutter test integration_test/app_test.dart -d <device_id>` | Tidak dapat dijalankan di mesin ini |


## Temuan yang belum terselesaikan

1. **Integration test belum dieksekusi pada perangkat.** Tidak ada emulator
   Android, Chrome tidak mendukung `flutter test` untuk `integration_test`, dan
   Visual Studio tidak terpasang. Perintah dan keluaran percobaan disimpan apa
   adanya di `docs/verification/integration_test.txt`.
2. **Cakupan cabang tidak tersedia.** `lcov` dari Dart hanya melaporkan baris
   (0/0 cabang). Baris yang dieksekusi belum tentu berarti semua cabang
   `if/else` diperiksa; dua cabang snackbar kegagalan masih terbuka.
3. **Implementasi repository produksi tidak diuji.** `InMemoryTaskRepository`
   hanya data demo. Saat diganti API atau SQLite, kontrak `TaskRepository`
   tetap, tetapi implementasi baru memerlukan tes kontrak tersendiri.
4. **Validasi hanya di lapisan domain dan form.** Belum ada pengujian untuk
   karakter Unicode atau emoji pada judul; aturan saat ini menghitung panjang
   berdasarkan `String.length` (code unit), bukan grapheme.

## Penggunaan AI


| Usulan AI | Keputusan | Alasan |
|---|---|---|
| Uji batas 60 vs 61 karakter | **Diterima** | Kesalahan off-by-one mudah terjadi dan tidak terlihat dari UI |
| Uji judul duplikat beda kapital | **Diterima** | Aturan bisnis nyata; fake dapat menyiapkan data awal |
| Uji loading dengan `Completer` | **Diterima** | Menguji state tanpa jeda waktu tetap |
| Uji error muat + tombol coba lagi | **Diterima** | Dua state yang sering terlewat karena hanya menguji data sukses |
| Tambah `mockito` + `build_runner` | **Ditolak** | Fake manual cukup untuk tiga kelas dan lebih mudah dibaca |
| Uji setiap getter entity | **Ditolak** | Tidak memeriksa perilaku; hanya menaikkan angka cakupan |
| Uji integrasi memakai Chrome | **Ditolak** | Flutter menolak integration test di web; bukan sekadar konfigurasi |
| Kejar cakupan 100% | **Ditolak** | Menambah tes tanpa nilai; temuan dicatat terbuka |

## Refleksi

**1. Bug apa yang paling mungkin terlewat tanpa pengujian yang ditulis?**

Bug pada transisi state. Contohnya dialog yang tertutup walaupun penyimpanan
gagal, atau papan yang tampak kosong ketika repository melempar error. Keduanya
tidak terlihat dari membaca kode sekilas dan baru muncul saat perangkat dipakai.
Widget test memaksa dua keadaan itu diperiksa secara eksplisit.

**2. Bagian mana yang perlu fake, dan bagaimana fake membuat pengujian lebih
konsisten?**

Sumber data tugas. Fake membuat tes tidak bergantung pada isi penyimpanan,
urutan eksekusi, atau koneksi. Fake juga dapat dipaksa gagal pada titik yang
tepat (muat, simpan, hapus), sesuatu yang sulit dilakukan pada API sungguhan.
Karena fake mencatat pemanggilan, tes dapat membuktikan bahwa validasi yang
gagal benar-benar **tidak** menulis apa pun.

**3. Apa perbedaan nilai pengujian widget dan integrasi pada fitur ini?**

Widget test cepat dan presisi: ia membuktikan satu layar bereaksi benar
terhadap satu keadaan, misalnya pesan validasi muncul atau filter menyaring
kartu. Namun widget test berjalan dengan fake dan tidak membuktikan aplikasi
benar-benar terpasang di perangkat. Integration test menutup celah itu, tetapi
lebih lambat dan rapuh; karena itu satu alur utama sudah cukup, bukan setiap
kombinasi.

## Cara menjalankan

```bash
cd 12-week-12-testing-quality-assurance
flutter pub get

# Pemeriksaan utama
flutter analyze
dart format --output=none --set-exit-if-changed lib test integration_test
flutter test

# Laporan cakupan
flutter test --coverage

# Menjalankan aplikasi
flutter run                 # perangkat/emulator
flutter run -d chrome       # alternatif web

# Pengujian integrasi (butuh perangkat/emulator aktif)
flutter test integration_test/app_test.dart -d <device_id>
```

Alur aplikasi: buka papan → ketuk **Tambah tugas** → isi judul → pilih kategori
→ **Simpan** → ketuk kartu untuk menandai selesai → gunakan filter
**Semua/Aktif/Selesai**.
