/// Jenis catatan telemetri yang ditampilkan di log lokal.
enum TelemetryKind { system, event, nonFatal, fatal }

extension TelemetryKindLabel on TelemetryKind {
  String get label => switch (this) {
    TelemetryKind.system => 'SISTEM',
    TelemetryKind.event => 'EVENT',
    TelemetryKind.nonFatal => 'NON-FATAL',
    TelemetryKind.fatal => 'FATAL',
  };
}

/// Satu catatan telemetri yang aman ditampilkan di aplikasi.
class TelemetryEntry {
  const TelemetryEntry({
    required this.kind,
    required this.name,
    required this.version,
    required this.timestamp,
    this.screen,
    this.message,
    this.parameters = const <String, Object>{},
  });

  final TelemetryKind kind;
  final String name;
  final String version;
  final DateTime timestamp;
  final String? screen;
  final String? message;
  final Map<String, Object> parameters;
}
