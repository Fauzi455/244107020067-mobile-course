/// Status satu tahap pipeline.
enum StageStatus { pending, running, passed, failed }

extension StageStatusLabel on StageStatus {
  String get label => switch (this) {
    StageStatus.pending => 'Menunggu',
    StageStatus.running => 'Berjalan',
    StageStatus.passed => 'Lulus',
    StageStatus.failed => 'Gagal',
  };

  bool get isFinal => this == StageStatus.passed || this == StageStatus.failed;
}

/// Satu langkah pipeline CI/CD beserta perintah yang diwakilinya.
class PipelineStage {
  const PipelineStage({
    required this.id,
    required this.title,
    required this.command,
    this.status = StageStatus.pending,
    this.durationMs = 0,
  });

  final String id;
  final String title;
  final String command;
  final StageStatus status;
  final int durationMs;

  PipelineStage copyWith({StageStatus? status, int? durationMs}) {
    return PipelineStage(
      id: id,
      title: title,
      command: command,
      status: status ?? this.status,
      durationMs: durationMs ?? this.durationMs,
    );
  }
}

/// Urutan tahap yang sama dengan isi `.github/workflows/flutter-ci.yml`.
const pipelineStages = <PipelineStage>[
  PipelineStage(
    id: 'format',
    title: 'Format kode',
    command: 'dart format --output=none --set-exit-if-changed .',
  ),
  PipelineStage(
    id: 'analyze',
    title: 'Analisis statis',
    command: 'flutter analyze --fatal-infos',
  ),
  PipelineStage(
    id: 'test',
    title: 'Pengujian',
    command: 'flutter test --coverage',
  ),
  PipelineStage(
    id: 'apk',
    title: 'Build APK',
    command: 'flutter build apk --release',
  ),
  PipelineStage(
    id: 'aab',
    title: 'Build AAB',
    command: 'flutter build appbundle --release',
  ),
  PipelineStage(
    id: 'upload',
    title: 'Unggah artefak',
    command: 'actions/upload-artifact@v4',
  ),
];
