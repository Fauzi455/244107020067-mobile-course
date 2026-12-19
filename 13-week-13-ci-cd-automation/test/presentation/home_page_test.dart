import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:week13_cicd/app.dart';
import 'package:week13_cicd/domain/pipeline.dart';
import 'package:week13_cicd/domain/pipeline_controller.dart';

Future<PipelineController> _pumpApp(
  WidgetTester tester, {
  PipelineController? controller,
}) async {
  final pipeline = controller ?? PipelineController(delay: (_) async {});
  addTearDown(pipeline.dispose);
  await tester.pumpWidget(ReleaseBoardApp(pipelineController: pipeline));
  await tester.pump();
  return pipeline;
}

Finder _stageLabel(String stageId, String label) {
  return find.descendant(
    of: find.byKey(Key('stage-$stageId')),
    matching: find.text(label),
  );
}

void main() {
  group('Rilis Board - tab Pipeline', () {
    testWidgets('menampilkan versi, status awal, dan enam tahap', (
      tester,
    ) async {
      await _pumpApp(tester);

      expect(find.text('Rilis Board'), findsOneWidget);
      expect(find.text('Week 13 · CI/CD Automation'), findsOneWidget);
      expect(find.text('1.1.0+2'), findsWidgets);
      expect(find.text('1.1.0'), findsOneWidget);
      expect(find.text('Siap dijalankan'), findsOneWidget);
      expect(
        find.text('Belum ada pemeriksaan yang dijalankan pada sesi ini.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('run-pipeline-button')), findsOneWidget);
      for (final stage in pipelineStages) {
        expect(find.byKey(Key('stage-${stage.id}')), findsOneWidget);
        expect(find.text(stage.title), findsOneWidget);
      }
      expect(find.text('Menunggu'), findsNWidgets(6));
      expect(find.byKey(const Key('reset-pipeline-button')), findsNothing);
    });

    testWidgets('menekan Jalankan membuat seluruh tahap lulus', (tester) async {
      final controller = await _pumpApp(tester);

      await tester.tap(find.byKey(const Key('run-pipeline-button')));
      await tester.pumpAndSettle();

      expect(controller.phase, PipelinePhase.passed);
      expect(find.text('Pipeline lulus'), findsOneWidget);
      expect(
        find.text('6 tahap lulus. Artefak siap ditinjau.'),
        findsOneWidget,
      );
      for (final stage in pipelineStages) {
        expect(_stageLabel(stage.id, 'Lulus'), findsOneWidget);
      }
      expect(find.text('Menunggu'), findsNothing);
      expect(find.byKey(const Key('reset-pipeline-button')), findsOneWidget);
    });

    testWidgets('tahap gagal ditampilkan dan tahap sesudahnya tetap menunggu', (
      tester,
    ) async {
      final controller = await _pumpApp(
        tester,
        controller: PipelineController(
          failAtStageId: 'test',
          delay: (_) async {},
        ),
      );

      await tester.tap(find.byKey(const Key('run-pipeline-button')));
      await tester.pumpAndSettle();

      expect(controller.phase, PipelinePhase.failed);
      expect(find.text('Pipeline gagal'), findsOneWidget);
      expect(find.textContaining('Tahap Pengujian gagal'), findsOneWidget);
      expect(_stageLabel('format', 'Lulus'), findsOneWidget);
      expect(_stageLabel('analyze', 'Lulus'), findsOneWidget);
      expect(_stageLabel('test', 'Gagal'), findsOneWidget);
      expect(_stageLabel('apk', 'Menunggu'), findsOneWidget);
      expect(_stageLabel('upload', 'Menunggu'), findsOneWidget);
    });

    testWidgets('tombol Jalankan nonaktif selama pipeline berjalan', (
      tester,
    ) async {
      final gates = <Completer<void>>[];
      await _pumpApp(
        tester,
        controller: PipelineController(
          delay: (_) {
            final gate = Completer<void>();
            gates.add(gate);
            return gate.future;
          },
        ),
      );

      await tester.tap(find.byKey(const Key('run-pipeline-button')));
      await tester.pump();

      final button = tester.widget<FilledButton>(
        find.byKey(const Key('run-pipeline-button')),
      );
      expect(button.onPressed, isNull);
      expect(find.text('Berjalan'), findsWidgets);
      expect(
        find.textContaining('Menjalankan Format kode (1/6)'),
        findsOneWidget,
      );

      for (var i = 0; i < 6; i++) {
        expect(gates.length, greaterThan(i));
        gates[i].complete();
        await tester.pump();
      }
      await tester.pumpAndSettle();

      expect(find.text('Pipeline lulus'), findsOneWidget);
    });

    testWidgets('Reset mengembalikan pipeline ke keadaan siap', (tester) async {
      await _pumpApp(tester);

      await tester.tap(find.byKey(const Key('run-pipeline-button')));
      await tester.pumpAndSettle();
      expect(find.text('Pipeline lulus'), findsOneWidget);

      await tester.tap(find.byKey(const Key('reset-pipeline-button')));
      await tester.pumpAndSettle();

      expect(find.text('Siap dijalankan'), findsOneWidget);
      expect(find.text('Menunggu'), findsNWidgets(6));
      expect(find.text('Lulus'), findsNothing);
      expect(find.byKey(const Key('reset-pipeline-button')), findsNothing);
    });
  });

  group('Rilis Board - tab Artefak', () {
    testWidgets('menampilkan dua artefak, retensi, dan peringatan signing', (
      tester,
    ) async {
      await _pumpApp(tester);

      await tester.tap(find.byKey(const Key('nav-artifacts')));
      await tester.pumpAndSettle();

      expect(find.text('2 artefak release'), findsOneWidget);
      expect(find.text('app-release.apk'), findsOneWidget);
      expect(find.text('app-release.aab'), findsOneWidget);
      expect(find.text('7 hari'), findsOneWidget);
      expect(find.byKey(const Key('artifact-apk')), findsOneWidget);
      expect(find.byKey(const Key('artifact-aab')), findsOneWidget);
      expect(find.textContaining('actions/upload-artifact@v4'), findsWidgets);
      expect(find.textContaining('debug signing'), findsOneWidget);
    });
  });

  group('Rilis Board - tab Rilis', () {
    testWidgets(
      'menampilkan versioning, rencana versi, dan checklist rahasia',
      (tester) async {
        await _pumpApp(tester);

        await tester.tap(find.byKey(const Key('nav-release')));
        await tester.pumpAndSettle();

        expect(find.text('Versi saat ini'), findsOneWidget);
        expect(find.text('Rencana versi berikutnya'), findsOneWidget);
        expect(find.text('1.2.0+3'), findsOneWidget);

        await tester.drag(
          find.byKey(const Key('release-list')),
          const Offset(0, -420),
        );
        await tester.pumpAndSettle();

        expect(find.text('Rahasia & konfigurasi'), findsOneWidget);
        expect(
          find.textContaining('Keystore, .env, dan key.properties'),
          findsOneWidget,
        );
        expect(
          find.textContaining('--dart-define bukan tempat secret'),
          findsOneWidget,
        );

        await tester.drag(
          find.byKey(const Key('release-list')),
          const Offset(0, -320),
        );
        await tester.pumpAndSettle();

        expect(find.text('Risiko yang belum ditangani'), findsOneWidget);
        expect(find.textContaining('Signing produksi belum'), findsOneWidget);
      },
    );

    testWidgets('pemilih bump menghitung versi patch, minor, dan major', (
      tester,
    ) async {
      await _pumpApp(tester);
      await tester.tap(find.byKey(const Key('nav-release')));
      await tester.pumpAndSettle();

      expect(find.text('1.2.0+3'), findsOneWidget);

      await tester.tap(find.text('Patch'));
      await tester.pumpAndSettle();
      expect(find.text('1.1.1+3'), findsOneWidget);

      await tester.tap(find.text('Major'));
      await tester.pumpAndSettle();
      expect(find.text('2.0.0+3'), findsOneWidget);

      await tester.tap(find.text('Minor'));
      await tester.pumpAndSettle();
      expect(find.text('1.2.0+3'), findsOneWidget);
    });

    testWidgets('tombol catatan rilis membuka lalu menutup bottom sheet', (
      tester,
    ) async {
      await _pumpApp(tester);
      await tester.tap(find.byKey(const Key('nav-release')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('release-notes-button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('release-notes-sheet')), findsOneWidget);
      expect(find.text('Catatan rilis v1.1.0'), findsOneWidget);
      expect(find.textContaining('Pipeline CI menjalankan'), findsOneWidget);
      expect(
        find.textContaining('signing produksi, uji perangkat'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('close-release-notes-button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('release-notes-sheet')), findsNothing);
    });
  });
}
