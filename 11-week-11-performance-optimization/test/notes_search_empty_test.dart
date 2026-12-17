// WIDGET TEST empty state hasil pencarian (Minggu 9).
//
// Memastikan pengguna melihat pesan "tidak cocok" beserta query yang mereka
// ketik, dan tombol hapus pencarian benar-benar memanggil callback.
// Widget diuji langsung karena presentasi murni (tanpa provider/database).

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week11_performance/features/notes/presentation/widgets/notes_search_empty.dart';

void main() {
  testWidgets('menampilkan query dan pesan tidak ada hasil', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: NotesSearchEmpty(query: 'zzz-tak-ada')),
      ),
    );

    expect(find.text('Tidak ada catatan yang cocok'), findsOneWidget);
    expect(find.textContaining('zzz-tak-ada'), findsOneWidget);
    expect(find.byKey(const Key('notes-search-clear-empty')), findsNothing);
  });

  testWidgets('tombol hapus pencarian memanggil callback', (tester) async {
    var cleared = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NotesSearchEmpty(
            query: 'belanja',
            onClear: () => cleared = true,
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('notes-search-clear-empty')));

    expect(cleared, isTrue);
  });
}
