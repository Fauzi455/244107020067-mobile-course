import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:week12_testing/app.dart';
import 'package:week12_testing/domain/repositories/task_repository.dart';

/// Membangun aplikasi utuh dengan repository pengganti, lalu menunggu semua
/// animasi dan future awal selesai.
Future<void> pumpTaskApp(WidgetTester tester, TaskRepository repository) async {
  await tester.pumpWidget(TaskQualityApp(repository: repository));
  await tester.pumpAndSettle();
}

/// Membuka dialog tambah tugas dan mengisi judul.
Future<void> openAddDialogAndType(WidgetTester tester, String title) async {
  await tester.tap(find.byKey(const Key('add-task-fab')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('task-title-field')), title);
  await tester.pump();
}
