import 'package:flutter/foundation.dart';

import '../core/release_version.dart';
import '../core/telemetry_entry.dart';
import '../core/telemetry_gateway.dart';
import '../core/telemetry_sanitizer.dart';
import '../core/triage_policy.dart';

/// Mode aktif layanan telemetri.
enum MonitoringMode { firebase, localOnly }

/// Error buatan untuk menguji jalur non-fatal tanpa data pengguna.
class BetaProbeException implements Exception {
  const BetaProbeException(this.message);

  final String message;

  @override
  String toString() => 'BetaProbeException: $message';
}

/// Menyimpan mirror log lokal dan meneruskan event/error ke gateway Firebase
/// bila tersedia. Semua data yang keluar sudah melewati [TelemetrySanitizer].
class TelemetryController extends ChangeNotifier {
  TelemetryController({this.gateway, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  /// Gateway opsional; null berarti aplikasi selalu memakai log lokal.
  final TelemetryGateway? gateway;
  final DateTime Function() _clock;
  final List<TelemetryEntry> _entries = <TelemetryEntry>[];
  MonitoringMode _mode = MonitoringMode.localOnly;
  bool _initialized = false;

  MonitoringMode get mode => _mode;

  bool get isInitialized => _initialized;

  bool get isFirebaseMode => _mode == MonitoringMode.firebase;

  List<TelemetryEntry> get entries =>
      List<TelemetryEntry>.unmodifiable(_entries.reversed);

  int get eventCount =>
      _entries.where((entry) => entry.kind == TelemetryKind.event).length;

  int get nonFatalCount =>
      _entries.where((entry) => entry.kind == TelemetryKind.nonFatal).length;

  int get fatalCount =>
      _entries.where((entry) => entry.kind == TelemetryKind.fatal).length;

  TriageDecision get triageDecision => TriagePolicy.evaluate(
    TriageSignals(
      fatalErrors: fatalCount,
      firebaseVerified: isFirebaseMode,
      productionSigningReady: false,
      testerFeedbackCollected: false,
    ),
  );

  Future<void> initialize({bool attachErrorHandlers = true}) async {
    if (_initialized) return;

    var firebaseReady = false;
    final gateway = this.gateway;
    if (gateway != null) {
      try {
        firebaseReady = await gateway.initialize();
      } catch (_) {
        firebaseReady = false;
      }
    }

    if (firebaseReady) {
      _mode = MonitoringMode.firebase;
      if (attachErrorHandlers) {
        gateway?.installErrorHandlers();
      }
    } else {
      _mode = MonitoringMode.localOnly;
      if (attachErrorHandlers) {
        _attachLocalErrorHandlers();
      }
      _entries.add(
        TelemetryEntry(
          kind: TelemetryKind.system,
          name: 'monitoring_fallback',
          message:
              'Firebase belum terkonfigurasi; event dan error dicatat '
              'ke log lokal.',
          version: currentCandidate.label,
          timestamp: _clock(),
        ),
      );
    }

    _initialized = true;
    notifyListeners();
  }

  Future<TelemetryEntry> sendBetaFeedback({
    String screenName = 'beta_feedback_page',
  }) async {
    final parameters = TelemetrySanitizer.sanitizeParameters(<String, Object?>{
      'screen_name': screenName,
    });

    var delivery = 'Dicatat di log lokal (Firebase belum aktif).';
    final gateway = this.gateway;
    if (_mode == MonitoringMode.firebase && gateway != null) {
      try {
        await gateway.logEvent(
          name: 'beta_feedback_sent',
          parameters: parameters,
        );
        delivery = 'Dikirim ke Firebase Analytics.';
      } catch (_) {
        _mode = MonitoringMode.localOnly;
        delivery = 'Pengiriman Firebase gagal; dicatat di log lokal.';
      }
    }

    final entry = TelemetryEntry(
      kind: TelemetryKind.event,
      name: 'beta_feedback_sent',
      screen: parameters['screen_name']?.toString(),
      message: delivery,
      parameters: parameters,
      version: currentCandidate.label,
      timestamp: _clock(),
    );
    _entries.add(entry);
    notifyListeners();
    return entry;
  }

  Future<TelemetryEntry> recordTestNonFatal() async {
    const exception = BetaProbeException('Uji error non-fatal Week 14');
    final stack = StackTrace.current;

    var delivery = 'Dicatat di log lokal (Firebase belum aktif).';
    final gateway = this.gateway;
    if (_mode == MonitoringMode.firebase && gateway != null) {
      try {
        await gateway.recordError(
          error: exception,
          stack: stack,
          reason: 'beta_probe_non_fatal',
          fatal: false,
        );
        delivery = 'Diantrekan ke Firebase Crashlytics sebagai non-fatal.';
      } catch (_) {
        _mode = MonitoringMode.localOnly;
        delivery = 'Pengiriman Firebase gagal; dicatat di log lokal.';
      }
    }

    final entry = TelemetryEntry(
      kind: TelemetryKind.nonFatal,
      name: 'BetaProbeException',
      screen: 'beta_feedback_page',
      message: 'Uji error non-fatal Week 14. $delivery',
      version: currentCandidate.label,
      timestamp: _clock(),
    );
    _entries.add(entry);
    notifyListeners();
    return entry;
  }

  /// Dipakai handler error lokal dan dapat diuji langsung.
  void handleUnhandledError(Object error, StackTrace stack) {
    _entries.add(
      TelemetryEntry(
        kind: TelemetryKind.fatal,
        name: error.runtimeType.toString(),
        screen: 'global_handler',
        message: error.toString(),
        version: currentCandidate.label,
        timestamp: _clock(),
      ),
    );
    notifyListeners();
  }

  void clearLog() {
    _entries.clear();
    notifyListeners();
  }

  void _attachLocalErrorHandlers() {
    FlutterError.onError = (details) {
      handleUnhandledError(
        details.exception,
        details.stack ?? StackTrace.current,
      );
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      handleUnhandledError(error, stack);
      return true;
    };
  }
}
