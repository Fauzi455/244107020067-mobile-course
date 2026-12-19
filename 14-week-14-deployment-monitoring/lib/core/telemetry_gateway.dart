/// Kontrak adaptor telemetri agar controller mudah diuji dan bisa berganti
/// backend tanpa mengubah UI.
abstract class TelemetryGateway {
  Future<bool> initialize();

  bool get isInitialized;

  void installErrorHandlers();

  Future<void> logEvent({
    required String name,
    required Map<String, Object> parameters,
  });

  Future<void> recordError({
    required Object error,
    required StackTrace stack,
    required String reason,
    required bool fatal,
  });
}
