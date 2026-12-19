import 'package:flutter_test/flutter_test.dart';
import 'package:week15_secure_mobile/domain/log_console_controller.dart';

void main() {
  group('LogConsoleController', () {
    test('keadaan awal kosong', () {
      final controller = LogConsoleController();

      expect(controller.sampleLoaded, isFalse);
      expect(controller.result, isNull);
      expect(controller.hasRedaction, isFalse);
      expect(controller.audit, isEmpty);
      expect(controller.rawSample, contains('DEMO_ACCESS_TOKEN_SINTETIS'));
    });

    test('loadSample memuat contoh mentah tanpa menyimpan ke buffer', () {
      final controller = LogConsoleController();
      var notified = 0;
      controller.addListener(() => notified++);

      controller.loadSample();

      expect(controller.sampleLoaded, isTrue);
      expect(controller.result, isNull);
      expect(controller.audit, isEmpty);
      expect(notified, 1);
    });

    test(
      'redactSample menghasilkan sembilan penyamaran dan satu audit aman',
      () {
        final controller = LogConsoleController();

        controller.redactSample();

        final result = controller.result!;
        expect(controller.sampleLoaded, isTrue);
        expect(result.count, 9);
        expect(result.text, isNot(contains('DEMO_ACCESS_TOKEN')));
        expect(result.text, isNot(contains('mahasiswa@example.test')));
        expect(result.text, contains('https://api.example.test/v1/notes'));
        expect(controller.audit, hasLength(1));
        expect(controller.audit.single.level, 'INFO');
        expect(
          controller.audit.single.message,
          'Contoh log sintetis diredaksi: 9 nilai disamarkan',
        );
        expect(controller.audit.single.message, isNot(contains('DEMO_')));
      },
    );

    test('clear mengosongkan hasil dan buffer', () {
      final controller = LogConsoleController();
      controller.redactSample();

      controller.clear();

      expect(controller.sampleLoaded, isFalse);
      expect(controller.result, isNull);
      expect(controller.hasRedaction, isFalse);
      expect(controller.audit, isEmpty);
    });
  });
}
