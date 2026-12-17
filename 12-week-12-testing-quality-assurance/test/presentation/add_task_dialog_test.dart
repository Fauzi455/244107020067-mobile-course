import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:week12_testing/domain/entities/task.dart';
import 'package:week12_testing/presentation/widgets/add_task_dialog.dart';

void main() {
  /// Membuka dialog dari sebuah tombol agar Navigator tersedia dan hasil
  /// `pop` dapat diperiksa.
  Future<List<bool?>> openDialog(
    WidgetTester tester,
    Future<String?> Function(String title, TaskCategory category) onSubmit,
  ) async {
    final results = <bool?>[];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () async {
                  final result = await showDialog<bool>(
                    context: context,
                    builder: (_) => AddTaskDialog(onSubmit: onSubmit),
                  );
                  results.add(result);
                },
                child: const Text('Buka dialog'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka dialog'));
    await tester.pumpAndSettle();
    return results;
  }

  testWidgets('menampilkan pesan validasi saat judul kosong', (tester) async {
    final submitted = <String>[];
    await openDialog(tester, (title, category) async {
      submitted.add(title);
      return null;
    });

    await tester.tap(find.byKey(const Key('save-task-button')));
    await tester.pumpAndSettle();

    expect(find.text('Judul tugas tidak boleh kosong.'), findsOneWidget);
    expect(submitted, isEmpty);
    expect(find.byKey(const Key('task-title-field')), findsOneWidget);
  });

  testWidgets('mengirim judul dan kategori lalu menutup dialog', (
    tester,
  ) async {
    final calls = <String>[];
    final results = await openDialog(tester, (title, category) async {
      calls.add('$title|${category.name}');
      return null;
    });

    await tester.enterText(
      find.byKey(const Key('task-title-field')),
      '  Siapkan demo  ',
    );
    await tester.tap(find.byKey(const Key('task-category-pribadi')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('save-task-button')));
    await tester.pumpAndSettle();

    expect(calls, ['  Siapkan demo  |pribadi']);
    expect(results, [true]);
    expect(find.byKey(const Key('task-title-field')), findsNothing);
  });

  testWidgets(
    'menampilkan pesan kesalahan dari onSubmit tanpa menutup dialog',
    (tester) async {
      final results = await openDialog(
        tester,
        (title, category) async => 'Judul sudah dipakai.',
      );

      await tester.enterText(
        find.byKey(const Key('task-title-field')),
        'Tugas duplikat',
      );
      await tester.tap(find.byKey(const Key('save-task-button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('dialog-error')), findsOneWidget);
      expect(find.text('Judul sudah dipakai.'), findsOneWidget);
      expect(find.byKey(const Key('task-title-field')), findsOneWidget);
      expect(results, isEmpty);
    },
  );

  testWidgets('menonaktifkan tombol selama penyimpanan berlangsung', (
    tester,
  ) async {
    final completer = Completer<String?>();
    await openDialog(tester, (title, category) => completer.future);

    await tester.enterText(
      find.byKey(const Key('task-title-field')),
      'Tugas lambat',
    );
    await tester.tap(find.byKey(const Key('save-task-button')));
    await tester.pump();

    final saveButton = tester.widget<FilledButton>(
      find.byKey(const Key('save-task-button')),
    );
    expect(saveButton.onPressed, isNull);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(null);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('task-title-field')), findsNothing);
  });

  testWidgets('tombol batal menutup dialog tanpa menyimpan', (tester) async {
    final calls = <String>[];
    final results = await openDialog(tester, (title, category) async {
      calls.add(title);
      return null;
    });

    await tester.tap(find.byKey(const Key('cancel-task-button')));
    await tester.pumpAndSettle();

    expect(calls, isEmpty);
    expect(results, [false]);
  });
}
