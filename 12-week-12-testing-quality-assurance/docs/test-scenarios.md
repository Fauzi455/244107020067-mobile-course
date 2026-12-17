# Skenario Pengujian

Dokumen ini mencatat perilaku yang diuji, alasannya, dan hasil yang diharapkan.
Isinya menjadi dasar seluruh berkas di `test/` dan `integration_test/`.

## 1. Perilaku yang dicatat

| # | Perilaku | Mengapa penting | Jenis | Berkas uji |
|:--:|---|---|---|---|
| 1 | Judul valid disimpan dengan spasi tepi dipangkas | Data yang tersimpan harus bersih; spasi tak terlihat sering lolos | Unit | `add_task_test.dart` |
| 2 | Judul kosong ditolak | Aturan bisnis paling dasar; tanpa ini papan bisa berisi tugas tanpa nama | Unit + Widget | `task_title_test.dart`, `tasks_page_test.dart` |
| 3 | Judul berisi spasi/tab/baris baru ditolak | Kasus tepi: `trim()` harus dijalankan sebelum pemeriksaan kosong | Unit | `task_title_test.dart` |
| 4 | Judul tepat 60 karakter diterima, 61 ditolak | Kasus batas; kesalahan `>=` vs `>` mudah terjadi | Unit | `task_title_test.dart` |
| 5 | Judul duplikat (beda huruf besar/kecil) ditolak | Kasus tepi aturan bisnis; mencegah entri ganda | Unit + Widget | `add_task_test.dart`, `tasks_page_test.dart` |
| 6 | Kegagalan memuat data menampilkan pesan + tombol coba lagi | Kegagalan jaringan tidak boleh tampil sebagai papan kosong | Unit + Widget | `tasks_controller_test.dart`, `tasks_page_test.dart` |
| 7 | Kegagalan menyimpan menahan dialog tetap terbuka | Pengguna tidak boleh kehilangan teks yang sudah diketik | Unit + Widget | `tasks_controller_test.dart`, `add_task_dialog_test.dart` |
| 8 | Mencentang tugas memperbarui progres | Perilaku utama yang dilihat pengguna | Unit + Widget | `tasks_controller_test.dart`, `tasks_page_test.dart` |
| 9 | Filter Selesai/Aktif hanya menampilkan kelompoknya | State turunan mudah salah saat daftar berubah | Unit + Widget | `tasks_controller_test.dart`, `tasks_page_test.dart` |
| 10 | Hapus tugas menghilangkan kartu dan menampilkan konfirmasi | Aksi destruktif perlu umpan balik yang jelas | Widget | `tasks_page_test.dart` |
| 11 | Alur utama: tambah tugas → tandai selesai → filter | Memastikan lapisan UI, controller, dan repository bekerja bersama | Integrasi | `integration_test/app_test.dart` |

## 2. Rincian Arrange–Act–Assert

### Skenario 4 — batas panjang judul (kasus tepi)

```dart
// Arrange
final input = 'a' * taskTitleMaxLength;      // tepat 60 karakter

// Act
final result = validateTaskTitle(input);

// Assert
expect(result, isNull);                      // 60 diterima
expect(validateTaskTitle('a' * 61), isNotNull); // 61 ditolak
```

Yang dijaga: kesalahan off-by-one pada aturan panjang maksimum. Jika batas
diubah menjadi 59 atau 61, kedua `expect` gagal.

### Skenario 5 — judul duplikat (kasus tepi)

```dart
// Arrange
final repository = FakeTaskRepository(
  tasks: const [Task(id: 't1', title: 'Baca materi')],
);
final addTask = AddTask(repository);

// Act + Assert
await expectLater(
  addTask(title: 'baca MATERI', category: TaskCategory.proyek),
  throwsA(isA<DuplicateTaskException>()),
);
expect(repository.savedTasks, isEmpty); // tidak ada penulisan setengah jadi
```

Yang dijaga: perbandingan judul memakai `toLowerCase()`. Jika perbandingan
dihapus, test gagal karena tugas ganda tersimpan.

### Skenario 6 — repository gagal dimuat (kegagalan)

```dart
// Arrange
repository.loadError = Exception('offline');
await controller.load();

// Assert
expect(controller.state.hasError, isTrue);
expect(controller.state.errorMessage, contains('gagal dimuat'));

// Act: pulihkan repository lalu muat ulang
repository.loadError = null;
await controller.load();

// Assert
expect(controller.state.hasError, isFalse);
expect(controller.state.tasks, hasLength(2));
```

Yang dijaga: error tidak diam-diam berubah menjadi daftar kosong, dan state
dapat pulih tanpa membuat controller baru.

### Skenario 11 — alur utama (integrasi)

```dart
app.main();
await tester.pumpAndSettle();

await tester.tap(find.byKey(const Key('add-task-fab')));
await tester.enterText(find.byKey(const Key('task-title-field')), 'Uji alur integrasi');
await tester.tap(find.byKey(const Key('save-task-button')));
await tester.pumpAndSettle();

expect(find.text('Uji alur integrasi'), findsOneWidget);
```

Yang dijaga: `Key` yang sama dipakai widget test dan integration test, sehingga
perubahan nama tombol tidak membuat alur diam-diam rusak.

## 3. Sebaran berkas uji

| Berkas | Jumlah tes | Fokus |
|---|---:|---|
| `test/core/task_title_test.dart` | 10 | Validasi judul: kosong, spasi, batas 60, trim |
| `test/domain/add_task_test.dart` | 6 | Use case: trim, validasi, duplikat, error repository |
| `test/domain/task_test.dart` | 7 | Entity: `copyWith`, kesetaraan nilai, label kategori |
| `test/presentation/tasks_controller_test.dart` | 13 | State loading/error, tambah, toggle, hapus, filter |
| `test/presentation/tasks_page_test.dart` | 11 | Widget: daftar, empty state, dialog, validasi, filter, hapus |
| `test/presentation/add_task_dialog_test.dart` | 5 | Dialog: validasi, kirim data, error inline, tombol nonaktif |
| `test/presentation/task_tile_test.dart` | 4 | Kartu tugas: status selesai, callback toggle/hapus |
| **Total** | **56** | Semua lulus (`docs/verification/test.txt`) |

## 4. Hasil

- `flutter test` → **56 tes lulus** dalam ±18 detik.
- `flutter test --coverage` → **404/412 baris (98,06%)**.
- `flutter analyze` → **No issues found**.
- Integration test: berkas siap, tetapi tidak dapat dijalankan pada mesin ini
  karena tidak ada emulator/perangkat Android. Rincian pada
  `docs/verification/integration_test.txt`.
