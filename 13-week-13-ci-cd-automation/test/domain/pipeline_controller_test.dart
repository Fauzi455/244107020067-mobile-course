import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:week13_cicd/domain/pipeline.dart';
import 'package:week13_cicd/domain/pipeline_controller.dart';

Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
  group('PipelineController', () {
    test('keadaan awal siap dengan enam tahap menunggu', () {
      final controller = PipelineController(delay: (_) async {});
      addTearDown(controller.dispose);

      expect(controller.phase, PipelinePhase.ready);
      expect(controller.statusHeadline, 'Siap dijalankan');
      expect(controller.statusDetail, contains('Belum ada pemeriksaan'));
      expect(controller.stages, hasLength(6));
      expect(
        controller.stages.every((stage) => stage.status == StageStatus.pending),
        isTrue,
      );
      expect(controller.progress, 0);
      expect(controller.isRunning, isFalse);
    });

    test('run menandai seluruh tahap lulus', () async {
      final controller = PipelineController(delay: (_) async {});
      addTearDown(controller.dispose);

      await controller.run();

      expect(controller.phase, PipelinePhase.passed);
      expect(controller.statusHeadline, 'Pipeline lulus');
      expect(controller.statusDetail, contains('6 tahap lulus'));
      expect(controller.progress, 1);
      expect(controller.completedCount, 6);
      expect(
        controller.stages.every((stage) => stage.status == StageStatus.passed),
        isTrue,
      );
      expect(controller.failedStage, isNull);
    });

    test('tahap yang gagal menghentikan tahap berikutnya', () async {
      final controller = PipelineController(
        failAtStageId: 'test',
        delay: (_) async {},
      );
      addTearDown(controller.dispose);

      await controller.run();

      expect(controller.phase, PipelinePhase.failed);
      expect(controller.statusHeadline, 'Pipeline gagal');
      expect(controller.statusDetail, contains('Tahap Pengujian gagal'));
      expect(controller.stages[0].status, StageStatus.passed);
      expect(controller.stages[1].status, StageStatus.passed);
      expect(controller.stages[2].status, StageStatus.failed);
      expect(controller.stages[2].id, 'test');
      expect(controller.stages[3].status, StageStatus.pending);
      expect(controller.stages[5].status, StageStatus.pending);
      expect(controller.completedCount, 2);
      expect(controller.failedStage?.id, 'test');
    });

    test(
      'menampilkan tahap yang sedang berjalan dan progres bertahap',
      () async {
        final gates = <Completer<void>>[];
        final controller = PipelineController(
          stepDuration: Duration.zero,
          delay: (_) {
            final gate = Completer<void>();
            gates.add(gate);
            return gate.future;
          },
        );
        addTearDown(controller.dispose);

        final run = controller.run();

        expect(controller.phase, PipelinePhase.running);
        expect(controller.isRunning, isTrue);
        expect(controller.stages[0].status, StageStatus.running);
        expect(controller.statusDetail, contains('Format kode (1/6)'));

        gates[0].complete();
        await _flush();

        expect(controller.stages[0].status, StageStatus.passed);
        expect(controller.stages[1].status, StageStatus.running);
        expect(controller.completedCount, 1);
        expect(controller.progress, closeTo(1 / 6, 0.0001));

        for (var i = 1; i < 6; i++) {
          expect(gates.length, greaterThan(i));
          gates[i].complete();
          await _flush();
        }

        await run;
        expect(controller.phase, PipelinePhase.passed);
        expect(controller.completedCount, 6);
      },
    );

    test('run kedua saat masih berjalan diabaikan', () async {
      final gate = Completer<void>();
      var delayCalls = 0;
      final controller = PipelineController(
        stepDuration: Duration.zero,
        delay: (_) {
          delayCalls++;
          return gate.future;
        },
      );
      addTearDown(controller.dispose);

      final first = controller.run();
      final second = controller.run();

      expect(delayCalls, 1);
      gate.complete();
      await second;
      await first;

      expect(delayCalls, 6);
      expect(controller.phase, PipelinePhase.passed);
    });

    test(
      'reset tidak berlaku saat berjalan lalu mengembalikan keadaan awal',
      () async {
        final gate = Completer<void>();
        final controller = PipelineController(
          stepDuration: Duration.zero,
          delay: (_) => gate.future,
        );
        addTearDown(controller.dispose);

        final run = controller.run();
        controller.reset();
        expect(controller.phase, PipelinePhase.running);

        gate.complete();
        await run;
        expect(controller.phase, PipelinePhase.passed);

        controller.reset();
        expect(controller.phase, PipelinePhase.ready);
        expect(controller.progress, 0);
        expect(controller.statusHeadline, 'Siap dijalankan');
        expect(
          controller.stages.every(
            (stage) => stage.status == StageStatus.pending,
          ),
          isTrue,
        );
      },
    );

    test('menghormati daftar tahap kustom dan memakainya saat reset', () async {
      const custom = [
        PipelineStage(id: 'a', title: 'A', command: 'perintah-a'),
        PipelineStage(id: 'b', title: 'B', command: 'perintah-b'),
      ];
      final controller = PipelineController(
        stages: custom,
        delay: (_) async {},
      );
      addTearDown(controller.dispose);

      expect(controller.stages, hasLength(2));
      await controller.run();
      expect(
        controller.stages.every((s) => s.status == StageStatus.passed),
        isTrue,
      );

      controller.reset();
      expect(controller.stages, hasLength(2));
      expect(controller.stages.first.title, 'A');
      expect(
        controller.stages.every((s) => s.status == StageStatus.pending),
        isTrue,
      );
    });

    test(
      'bisa dijalankan ulang setelah gagal dan mengulang dari tahap pertama',
      () async {
        final controller = PipelineController(
          failAtStageId: 'test',
          delay: (_) async {},
        );
        addTearDown(controller.dispose);

        await controller.run();
        expect(controller.phase, PipelinePhase.failed);
        expect(controller.stages[0].status, StageStatus.passed);
        expect(controller.completedCount, 2);

        await controller.run();

        expect(controller.phase, PipelinePhase.failed);
        expect(controller.stages[0].status, StageStatus.passed);
        expect(controller.stages[2].status, StageStatus.failed);
        expect(controller.stages[3].status, StageStatus.pending);
        expect(controller.completedCount, 2);
      },
    );
  });
}
