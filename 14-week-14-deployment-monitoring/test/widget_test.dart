import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:week14_deployment/app.dart';
import 'package:week14_deployment/core/telemetry_gateway.dart';
import 'package:week14_deployment/domain/telemetry_controller.dart';

class FakeWidgetGateway implements TelemetryGateway {
  FakeWidgetGateway({this.initResult = true});

  final bool initResult;
  bool _initialized = false;
  final List<String> events = <String>[];
  int recordedErrors = 0;

  @override
  Future<bool> initialize() async {
    _initialized = initResult;
    return initResult;
  }

  @override
  bool get isInitialized => _initialized;

  @override
  void installErrorHandlers() {}

  @override
  Future<void> logEvent({
    required String name,
    required Map<String, Object> parameters,
  }) async {
    events.add(name);
  }

  @override
  Future<void> recordError({
    required Object error,
    required StackTrace stack,
    required String reason,
    required bool fatal,
  }) async {
    recordedErrors++;
  }
}

Future<TelemetryController> pumpBetaPulse(
  WidgetTester tester, {
  TelemetryGateway? gateway,
}) async {
  final controller = TelemetryController(
    gateway: gateway,
    clock: () => DateTime(2026, 12, 17, 9, 5, 7),
  );
  await controller.initialize(attachErrorHandlers: false);
  await tester.pumpWidget(BetaPulseApp(telemetry: controller));
  await tester.pumpAndSettle();
  return controller;
}

Future<void> openTab(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

String metricValue(WidgetTester tester, String key) {
  return tester.widget<Text>(find.byKey(Key(key))).data!;
}

void main() {
  testWidgets('tab kandidat menampilkan versi dan checklist preflight', (
    tester,
  ) async {
    await pumpBetaPulse(tester);

    expect(find.text('Beta Pulse'), findsOneWidget);
    expect(find.text('Week 14 · Deployment & Monitoring'), findsOneWidget);
    expect(find.text('KANDIDAT BETA'), findsOneWidget);
    expect(find.text('1.2.0+5'), findsWidgets);
    expect(find.text('v1.2.0-beta.1'), findsWidgets);
    expect(find.text('5/5 lulus'), findsOneWidget);
    expect(find.text('Lulus'), findsNWidgets(5));
    for (final id in <String>['format', 'analyze', 'test', 'aab', 'apk']) {
      expect(find.byKey(Key('preflight-$id')), findsOneWidget);
    }
    expect(find.text('Perubahan di beta ini'), findsOneWidget);
    expect(find.text('Versioning kandidat'), findsOneWidget);
    expect(
      find.textContaining('Unggahan ulang berikutnya: 1.2.0+6'),
      findsOneWidget,
    );
    expect(find.textContaining('docs/verification'), findsOneWidget);
  });

  testWidgets('tab telemetri mencatat event dan error non-fatal lokal', (
    tester,
  ) async {
    await pumpBetaPulse(tester);
    await openTab(tester, 'nav-telemetry');

    expect(find.text('Mode log lokal'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('monitoring-mode-badge')),
        matching: find.text('LOKAL'),
      ),
      findsOneWidget,
    );
    expect(find.text('1 entri'), findsOneWidget);

    final eventButton = find.byKey(const Key('send-event-button'));
    await tester.ensureVisible(eventButton);
    await tester.pumpAndSettle();
    await tester.tap(eventButton);
    await tester.pumpAndSettle();

    expect(
      find.text('beta_feedback_sent dicatat di log lokal.'),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('log-entry-0')),
        matching: find.text('beta_feedback_sent'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('log-entry-0')),
        matching: find.text('screen_name=beta_feedback_page'),
      ),
      findsOneWidget,
    );

    final nonFatalButton = find.byKey(const Key('send-nonfatal-button'));
    await tester.ensureVisible(nonFatalButton);
    await tester.pumpAndSettle();
    await tester.tap(nonFatalButton);
    await tester.pumpAndSettle();

    expect(
      find.text('Error non-fatal uji dicatat di log lokal.'),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('log-entry-0')),
        matching: find.text('BetaProbeException'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('tab telemetri memakai gateway Firebase saat tersedia', (
    tester,
  ) async {
    final gateway = FakeWidgetGateway();
    await pumpBetaPulse(tester, gateway: gateway);
    await openTab(tester, 'nav-telemetry');

    expect(find.text('Firebase aktif'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('monitoring-mode-badge')),
        matching: find.text('FIREBASE'),
      ),
      findsOneWidget,
    );

    final eventButton = find.byKey(const Key('send-event-button'));
    await tester.ensureVisible(eventButton);
    await tester.pumpAndSettle();
    await tester.tap(eventButton);
    await tester.pumpAndSettle();

    expect(gateway.events, <String>['beta_feedback_sent']);
    expect(
      find.text('beta_feedback_sent dikirim ke Firebase Analytics.'),
      findsOneWidget,
    );

    final nonFatalButton = find.byKey(const Key('send-nonfatal-button'));
    await tester.ensureVisible(nonFatalButton);
    await tester.pumpAndSettle();
    await tester.tap(nonFatalButton);
    await tester.pumpAndSettle();

    expect(gateway.recordedErrors, 1);
  });

  testWidgets('tombol bersihkan menghapus seluruh log lokal', (tester) async {
    await pumpBetaPulse(tester);
    await openTab(tester, 'nav-telemetry');

    final eventButton = find.byKey(const Key('send-event-button'));
    await tester.ensureVisible(eventButton);
    await tester.pumpAndSettle();
    await tester.tap(eventButton);
    await tester.pumpAndSettle();

    final clearButton = find.byKey(const Key('clear-telemetry-button'));
    await tester.ensureVisible(clearButton);
    await tester.pumpAndSettle();
    await tester.tap(clearButton);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('telemetry-empty')), findsOneWidget);
    expect(find.text('0 entri'), findsOneWidget);
  });

  testWidgets('triage menahan perluasan dan membuka lembar detail', (
    tester,
  ) async {
    await pumpBetaPulse(tester);
    await openTab(tester, 'nav-triage');

    expect(find.text('Tahan perluasan beta'), findsOneWidget);
    expect(find.text('KEPUTUSAN TRIAGE'), findsOneWidget);
    expect(find.textContaining('Dashboard Firebase Analytics'), findsWidgets);
    expect(find.textContaining('debug signing'), findsWidgets);
    expect(find.textContaining('umpan balik tester'), findsWidgets);

    final detailButton = find.byKey(const Key('triage-detail-button'));
    await tester.ensureVisible(detailButton);
    await tester.pumpAndSettle();
    await tester.tap(detailButton);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('triage-sheet')), findsOneWidget);
    expect(find.text('Detail triage beta'), findsOneWidget);
    expect(find.text('Bukti yang masih kurang'), findsOneWidget);
    expect(find.text('Langkah berikutnya'), findsOneWidget);

    final closeButton = find.byKey(const Key('close-triage-sheet-button'));
    await tester.ensureVisible(closeButton);
    await tester.pumpAndSettle();
    await tester.tap(closeButton);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('triage-sheet')), findsNothing);
  });

  testWidgets('triage berubah menjadi stop and fix setelah crash fatal', (
    tester,
  ) async {
    final controller = await pumpBetaPulse(tester);
    controller.handleUnhandledError(StateError('rusak'), StackTrace.current);
    await tester.pumpAndSettle();
    await openTab(tester, 'nav-triage');

    expect(find.text('Hentikan perluasan & perbaiki'), findsOneWidget);
    expect(metricValue(tester, 'metric-fatal-value'), '1');

    await tester.tap(find.byKey(const Key('triage-detail-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('triage-sheet')), findsOneWidget);

    await tester.tap(find.byKey(const Key('close-triage-sheet')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('triage-sheet')), findsNothing);
  });

  testWidgets('metrik triage mengikuti log lokal', (tester) async {
    final controller = await pumpBetaPulse(tester);
    await controller.sendBetaFeedback();
    await controller.recordTestNonFatal();
    await tester.pumpAndSettle();
    await openTab(tester, 'nav-triage');

    expect(metricValue(tester, 'metric-events-value'), '1');
    expect(metricValue(tester, 'metric-nonfatal-value'), '1');
    expect(metricValue(tester, 'metric-fatal-value'), '0');
  });

  testWidgets('perpindahan tab mempertahankan log lokal', (tester) async {
    await pumpBetaPulse(tester);
    await openTab(tester, 'nav-telemetry');

    final eventButton = find.byKey(const Key('send-event-button'));
    await tester.ensureVisible(eventButton);
    await tester.pumpAndSettle();
    await tester.tap(eventButton);
    await tester.pumpAndSettle();
    expect(find.text('2 entri'), findsOneWidget);

    await openTab(tester, 'nav-candidate');
    expect(find.text('KANDIDAT BETA'), findsOneWidget);

    await openTab(tester, 'nav-telemetry');
    expect(find.text('2 entri'), findsOneWidget);
  });

  testWidgets('halaman triage menampilkan kartu risiko dan log AI', (
    tester,
  ) async {
    await pumpBetaPulse(tester);
    await openTab(tester, 'nav-triage');

    expect(find.byKey(const Key('ai-log-card')), findsOneWidget);
    expect(find.text('Log tersamarkan untuk AI'), findsOneWidget);
    expect(find.text('REDACTED'), findsOneWidget);
    expect(find.text('Risiko & keterbatasan'), findsOneWidget);
    expect(
      find.textContaining('Tidak ada perangkat atau emulator'),
      findsOneWidget,
    );
  });
}
