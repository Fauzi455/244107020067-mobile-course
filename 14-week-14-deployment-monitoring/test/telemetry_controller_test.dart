import 'package:flutter_test/flutter_test.dart';
import 'package:week14_deployment/core/telemetry_entry.dart';
import 'package:week14_deployment/core/telemetry_gateway.dart';
import 'package:week14_deployment/core/triage_policy.dart';
import 'package:week14_deployment/domain/telemetry_controller.dart';

/// Gateway palsu untuk menguji kedua mode tanpa Firebase sungguhan.
class FakeTelemetryGateway implements TelemetryGateway {
  FakeTelemetryGateway({
    this.initResult = true,
    this.initThrows = false,
    this.eventThrows = false,
    this.errorThrows = false,
  });

  final bool initResult;
  final bool initThrows;
  final bool eventThrows;
  final bool errorThrows;

  int initCalls = 0;
  bool handlersInstalled = false;
  bool _initialized = false;
  final List<({String name, Map<String, Object> parameters})> events =
      <({String name, Map<String, Object> parameters})>[];
  final List<({Object error, String reason, bool fatal})> errors =
      <({Object error, String reason, bool fatal})>[];

  @override
  Future<bool> initialize() async {
    initCalls++;
    if (initThrows) {
      throw StateError('inisialisasi gagal');
    }
    _initialized = initResult;
    return initResult;
  }

  @override
  bool get isInitialized => _initialized;

  @override
  void installErrorHandlers() {
    handlersInstalled = true;
  }

  @override
  Future<void> logEvent({
    required String name,
    required Map<String, Object> parameters,
  }) async {
    if (eventThrows) {
      throw StateError('pengiriman event gagal');
    }
    events.add((name: name, parameters: parameters));
  }

  @override
  Future<void> recordError({
    required Object error,
    required StackTrace stack,
    required String reason,
    required bool fatal,
  }) async {
    if (errorThrows) {
      throw StateError('pengiriman error gagal');
    }
    errors.add((error: error, reason: reason, fatal: fatal));
  }
}

void main() {
  group('TelemetryController.initialize', () {
    test('tanpa gateway langsung memakai log lokal', () async {
      final controller = TelemetryController();

      expect(controller.isInitialized, isFalse);
      expect(controller.mode, MonitoringMode.localOnly);

      await controller.initialize(attachErrorHandlers: false);

      expect(controller.isInitialized, isTrue);
      expect(controller.isFirebaseMode, isFalse);
      expect(controller.entries, hasLength(1));
      expect(controller.entries.single.kind, TelemetryKind.system);
      expect(controller.entries.single.name, 'monitoring_fallback');
      expect(controller.entries.single.message, contains('log lokal'));
    });

    test('gateway sukses mengaktifkan mode Firebase', () async {
      final gateway = FakeTelemetryGateway();
      final controller = TelemetryController(gateway: gateway);

      await controller.initialize();

      expect(gateway.initCalls, 1);
      expect(gateway.handlersInstalled, isTrue);
      expect(controller.isFirebaseMode, isTrue);
      expect(controller.entries, isEmpty);
    });

    test('attachErrorHandlers false tidak memasang handler gateway', () async {
      final gateway = FakeTelemetryGateway();
      final controller = TelemetryController(gateway: gateway);

      await controller.initialize(attachErrorHandlers: false);

      expect(gateway.handlersInstalled, isFalse);
      expect(controller.isFirebaseMode, isTrue);
    });

    test('gateway mengembalikan false memakai log lokal', () async {
      final controller = TelemetryController(
        gateway: FakeTelemetryGateway(initResult: false),
      );

      await controller.initialize(attachErrorHandlers: false);

      expect(controller.isFirebaseMode, isFalse);
      expect(controller.entries.single.name, 'monitoring_fallback');
    });

    test('gateway yang melempar exception tidak mematikan aplikasi', () async {
      final controller = TelemetryController(
        gateway: FakeTelemetryGateway(initThrows: true),
      );

      await controller.initialize(attachErrorHandlers: false);

      expect(controller.isFirebaseMode, isFalse);
      expect(controller.entries.single.name, 'monitoring_fallback');
    });

    test('initialize hanya dijalankan sekali', () async {
      final gateway = FakeTelemetryGateway();
      final controller = TelemetryController(gateway: gateway);

      await controller.initialize(attachErrorHandlers: false);
      await controller.initialize(attachErrorHandlers: false);

      expect(gateway.initCalls, 1);
      expect(controller.entries, isEmpty);
    });
  });

  group('TelemetryController.sendBetaFeedback', () {
    test('mode lokal mencatat event dengan parameter aman', () async {
      final controller = TelemetryController(
        clock: () => DateTime(2026, 12, 17, 9, 30, 5),
      );
      await controller.initialize(attachErrorHandlers: false);

      final entry = await controller.sendBetaFeedback();

      expect(entry.kind, TelemetryKind.event);
      expect(entry.name, 'beta_feedback_sent');
      expect(entry.screen, 'beta_feedback_page');
      expect(entry.parameters, <String, Object>{
        'screen_name': 'beta_feedback_page',
      });
      expect(entry.message, contains('log lokal'));
      expect(entry.version, '1.2.0+5');
      expect(entry.timestamp, DateTime(2026, 12, 17, 9, 30, 5));
      expect(controller.eventCount, 1);
    });

    test('screen name yang mengandung email dibuang', () async {
      final controller = TelemetryController();
      await controller.initialize(attachErrorHandlers: false);

      final entry = await controller.sendBetaFeedback(
        screenName: 'tester@example.com',
      );

      expect(entry.parameters, isEmpty);
      expect(entry.screen, isNull);
      expect(entry.message, contains('log lokal'));
    });

    test('mode Firebase mengirim event ke gateway', () async {
      final gateway = FakeTelemetryGateway();
      final controller = TelemetryController(gateway: gateway);
      await controller.initialize(attachErrorHandlers: false);

      final entry = await controller.sendBetaFeedback();

      expect(gateway.events, hasLength(1));
      expect(gateway.events.single.name, 'beta_feedback_sent');
      expect(gateway.events.single.parameters, <String, Object>{
        'screen_name': 'beta_feedback_page',
      });
      expect(entry.message, contains('Firebase Analytics'));
      expect(controller.isFirebaseMode, isTrue);
    });

    test('kegagalan gateway menurunkan mode ke log lokal', () async {
      final gateway = FakeTelemetryGateway(eventThrows: true);
      final controller = TelemetryController(gateway: gateway);
      await controller.initialize(attachErrorHandlers: false);

      final entry = await controller.sendBetaFeedback();

      expect(controller.isFirebaseMode, isFalse);
      expect(entry.message, contains('gagal'));
      expect(controller.eventCount, 1);
    });
  });

  group('TelemetryController.recordTestNonFatal', () {
    test('mode lokal mencatat error non-fatal', () async {
      final controller = TelemetryController();
      await controller.initialize(attachErrorHandlers: false);

      final entry = await controller.recordTestNonFatal();

      expect(entry.kind, TelemetryKind.nonFatal);
      expect(entry.name, 'BetaProbeException');
      expect(entry.message, contains('Uji error non-fatal Week 14'));
      expect(controller.nonFatalCount, 1);
      expect(controller.fatalCount, 0);
    });

    test('mode Firebase mengirim error non-fatal', () async {
      final gateway = FakeTelemetryGateway();
      final controller = TelemetryController(gateway: gateway);
      await controller.initialize(attachErrorHandlers: false);

      await controller.recordTestNonFatal();

      expect(gateway.errors, hasLength(1));
      expect(gateway.errors.single.fatal, isFalse);
      expect(gateway.errors.single.reason, 'beta_probe_non_fatal');
      expect(gateway.errors.single.error, isA<BetaProbeException>());
    });

    test('kegagalan gateway menurunkan mode ke log lokal', () async {
      final controller = TelemetryController(
        gateway: FakeTelemetryGateway(errorThrows: true),
      );
      await controller.initialize(attachErrorHandlers: false);

      final entry = await controller.recordTestNonFatal();

      expect(controller.isFirebaseMode, isFalse);
      expect(entry.message, contains('gagal'));
      expect(controller.nonFatalCount, 1);
    });
  });

  group('TelemetryController log dan triage', () {
    test('handleUnhandledError menambah hitungan fatal', () async {
      final controller = TelemetryController();
      await controller.initialize(attachErrorHandlers: false);

      controller.handleUnhandledError(StateError('rusak'), StackTrace.current);

      expect(controller.fatalCount, 1);
      expect(controller.entries.first.name, 'StateError');
      expect(controller.entries.first.screen, 'global_handler');
      expect(controller.triageDecision.status, TriageStatus.stopAndFix);
    });

    test('keputusan awal menahan perluasan beta', () async {
      final controller = TelemetryController();
      await controller.initialize(attachErrorHandlers: false);

      expect(controller.triageDecision.status, TriageStatus.hold);
    });

    test('entri terbaru muncul lebih dulu', () async {
      final controller = TelemetryController();
      await controller.initialize(attachErrorHandlers: false);

      await controller.sendBetaFeedback();
      await controller.recordTestNonFatal();

      expect(controller.entries.first.kind, TelemetryKind.nonFatal);
      expect(controller.entries.last.kind, TelemetryKind.system);
    });

    test('clearLog mengosongkan semua entri', () async {
      final controller = TelemetryController();
      await controller.initialize(attachErrorHandlers: false);
      await controller.sendBetaFeedback();
      await controller.recordTestNonFatal();

      controller.clearLog();

      expect(controller.entries, isEmpty);
      expect(controller.eventCount, 0);
      expect(controller.nonFatalCount, 0);
      expect(controller.fatalCount, 0);
    });

    test('notifyListeners dipanggil saat event dicatat', () async {
      final controller = TelemetryController();
      await controller.initialize(attachErrorHandlers: false);
      var notifications = 0;
      controller.addListener(() => notifications++);

      await controller.sendBetaFeedback();
      await controller.recordTestNonFatal();
      controller.handleUnhandledError(StateError('x'), StackTrace.current);
      controller.clearLog();

      expect(notifications, 4);
    });
  });
}
