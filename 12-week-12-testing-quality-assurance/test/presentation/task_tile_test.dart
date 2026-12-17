import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:week12_testing/domain/entities/task.dart';
import 'package:week12_testing/presentation/widgets/task_tile.dart';

void main() {
  Future<void> pumpTile(
    WidgetTester tester,
    Task task, {
    VoidCallback? onToggle,
    VoidCallback? onDelete,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TaskTile(
            task: task,
            onToggle: onToggle ?? () {},
            onDelete: onDelete ?? () {},
          ),
        ),
      ),
    );
  }

  testWidgets('menampilkan judul, kategori, dan penanda selesai', (
    tester,
  ) async {
    await pumpTile(
      tester,
      const Task(
        id: 't1',
        title: 'Review modul testing',
        category: TaskCategory.proyek,
        isDone: true,
      ),
    );

    expect(find.text('Review modul testing'), findsOneWidget);
    expect(find.text('Proyek'), findsOneWidget);
    expect(find.text('· selesai'), findsOneWidget);

    final checkbox = tester.widget<Checkbox>(
      find.byKey(const Key('task-checkbox-t1')),
    );
    expect(checkbox.value, isTrue);

    final title = tester.widget<Text>(find.text('Review modul testing'));
    expect(title.style?.decoration, TextDecoration.lineThrough);
  });

  testWidgets('tugas aktif tidak dicoret dan checkbox bernilai false', (
    tester,
  ) async {
    await pumpTile(tester, const Task(id: 't2', title: 'Tulis unit test'));

    final checkbox = tester.widget<Checkbox>(
      find.byKey(const Key('task-checkbox-t2')),
    );
    expect(checkbox.value, isFalse);

    final title = tester.widget<Text>(find.text('Tulis unit test'));
    expect(title.style?.decoration, isNot(TextDecoration.lineThrough));
    expect(find.text('· selesai'), findsNothing);
  });

  testWidgets('menekan checkbox memanggil onToggle', (tester) async {
    var toggles = 0;
    await pumpTile(
      tester,
      const Task(id: 't3', title: 'Baca materi'),
      onToggle: () => toggles++,
    );

    await tester.tap(find.byKey(const Key('task-checkbox-t3')));
    await tester.pump();

    expect(toggles, 1);
  });

  testWidgets('menekan tombol hapus memanggil onDelete', (tester) async {
    var deletes = 0;
    await pumpTile(
      tester,
      const Task(id: 't4', title: 'Baca materi'),
      onDelete: () => deletes++,
    );

    await tester.tap(find.byKey(const Key('task-delete-t4')));
    await tester.pump();

    expect(deletes, 1);
  });
}
