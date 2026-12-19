import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import 'telemetry_gateway.dart';

/// Gateway nyata ke Firebase Analytics dan Crashlytics.
///
/// Memerlukan konfigurasi platform (google-services.json untuk Android atau
/// firebase_options.dart hasil `flutterfire configure`). Bila konfigurasi
/// belum tersedia, [initialize] mengembalikan false agar controller memakai
/// log lokal tanpa membuat aplikasi gagal berjalan.
class FirebaseTelemetryGateway implements TelemetryGateway {
  bool _initialized = false;

  @override
  Future<bool> initialize() async {
    try {
      await Firebase.initializeApp();
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
      await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(true);
      _initialized = true;
      return true;
    } catch (_) {
      _initialized = false;
      return false;
    }
  }

  @override
  bool get isInitialized => _initialized;

  @override
  void installErrorHandlers() {
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      unawaited(
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true),
      );
      return true;
    };
  }

  @override
  Future<void> logEvent({
    required String name,
    required Map<String, Object> parameters,
  }) async {
    await FirebaseAnalytics.instance.logEvent(
      name: name,
      parameters: parameters,
    );
  }

  @override
  Future<void> recordError({
    required Object error,
    required StackTrace stack,
    required String reason,
    required bool fatal,
  }) async {
    await FirebaseCrashlytics.instance.recordError(
      error,
      stack,
      reason: reason,
      fatal: fatal,
    );
  }
}
