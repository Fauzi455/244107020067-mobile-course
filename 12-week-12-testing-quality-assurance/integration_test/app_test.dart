import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:week12_testing/main.dart' as app;

/// Pengujian integrasi alur utama Papan Tugas.
///
/// Berbeda dari widget test, berkas ini menjalankan aplikasi sungguhan
/// (`app.main()`) pada perangkat/emulator. Alurnya: buka papan, tambah tugas,
/// tandai selesai, lalu saring daftar.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('pengguna dapat menambah tugas lalu menandainya selesai', (
    tester,
  ) async {
    app.main();
    await tester.pumpAndSettle();

    // 1. Papan tampil dengan empat tugas contoh, dua sudah selesai.
    expect(find.text('Papan Tugas'), findsOneWidget);
    expect(find.text('2 dari 4 selesai'), findsOneWidget);

    // 2. Tambah satu tugas baru lewat dialog.
    await tester.tap(find.byKey(const Key('add-task-fab')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('task-title-field')),
      'Uji alur integrasi',
    );
    await tester.tap(find.byKey(const Key('task-category-proyek')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-task-button')));
    await tester.pumpAndSettle();

    expect(find.text('Uji alur integrasi'), findsOneWidget);
    expect(find.text('2 dari 5 selesai'), findsOneWidget);

    // 3. Tandai tugas baru sebagai selesai dengan mengetuk kartunya.
    await tester.ensureVisible(find.text('Uji alur integrasi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Uji alur integrasi'));
    await tester.pumpAndSettle();

    expect(find.text('3 dari 5 selesai'), findsOneWidget);

    // 4. Filter Selesai hanya menampilkan tugas yang sudah selesai.
    await tester.tap(find.text('Selesai'));
    await tester.pumpAndSettle();

    expect(find.text('Uji alur integrasi'), findsOneWidget);
    expect(find.text('Jalankan widget test halaman tugas'), findsNothing);
  });
}
