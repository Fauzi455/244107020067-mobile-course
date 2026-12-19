import 'package:flutter/foundation.dart';

import 'pipeline.dart';

/// Keadaan keseluruhan pipeline pada layar.
enum PipelinePhase { ready, running, passed, failed }

extension PipelinePhaseLabel on PipelinePhase {
  String get label => switch (this) {
    PipelinePhase.ready => 'Siap dijalankan',
    PipelinePhase.running => 'Pipeline berjalan',
    PipelinePhase.passed => 'Pipeline lulus',
    PipelinePhase.failed => 'Pipeline gagal',
  };
}

/// Fungsi jeda yang dapat diganti pada pengujian agar tidak bergantung waktu.
typedef PipelineDelay = Future<void> Function(Duration duration);

/// Pengendali simulasi pipeline di layar.
///
/// Logika tahap, kegagalan, dan reset dipisahkan dari widget sehingga dapat
/// diuji tanpa `pumpWidget`. Pada aplikasi nyata, tahap ini dijalankan oleh
/// GitHub Actions; di sini simulasi dipakai untuk memperlihatkan alur dan
/// mengunci perilakunya dengan tes.
class PipelineController extends ChangeNotifier {
  PipelineController({
    List<PipelineStage>? stages,
    this.stepDuration = const Duration(milliseconds: 650),
    this.failAtStageId,
    PipelineDelay? delay,
  }) : _initialStages = List.unmodifiable(stages ?? pipelineStages),
       _stages = List.of(stages ?? pipelineStages),
       _delay = delay ?? Future<void>.delayed;

  final Duration stepDuration;
  final String? failAtStageId;
  final PipelineDelay _delay;
  final List<PipelineStage> _initialStages;

  List<PipelineStage> _stages;
  PipelinePhase _phase = PipelinePhase.ready;
  int _completed = 0;
  bool _disposed = false;

  List<PipelineStage> get stages => List.unmodifiable(_stages);

  PipelinePhase get phase => _phase;

  bool get isRunning => _phase == PipelinePhase.running;

  int get completedCount => _completed;

  double get progress => _stages.isEmpty ? 0 : _completed / _stages.length;

  int get totalDurationMs =>
      _stages.fold(0, (sum, stage) => sum + stage.durationMs);

  PipelineStage? get failedStage {
    for (final stage in _stages) {
      if (stage.status == StageStatus.failed) return stage;
    }
    return null;
  }

  String get statusHeadline => _phase.label;

  String get statusDetail => switch (_phase) {
    PipelinePhase.ready =>
      'Belum ada pemeriksaan yang dijalankan pada sesi ini.',
    PipelinePhase.running => _runningDetail(),
    PipelinePhase.passed =>
      '${_stages.length} tahap lulus. Artefak siap ditinjau.',
    PipelinePhase.failed =>
      'Tahap ${failedStage?.title ?? 'tidak diketahui'} gagal. Perbaiki lalu jalankan ulang.',
  };

  String _runningDetail() {
    final runningIndex = _stages.indexWhere(
      (stage) => stage.status == StageStatus.running,
    );
    if (runningIndex == -1) return 'Menyiapkan tahap berikutnya.';
    final stage = _stages[runningIndex];
    return 'Menjalankan ${stage.title} (${runningIndex + 1}/${_stages.length})';
  }

  Future<void> run() async {
    if (isRunning) return;

    _stages = [
      for (final stage in _initialStages)
        stage.copyWith(status: StageStatus.pending, durationMs: 0),
    ];
    _completed = 0;
    _phase = PipelinePhase.running;
    notifyListeners();

    for (var index = 0; index < _stages.length; index++) {
      if (_disposed) return;

      final startedAt = DateTime.now();
      _stages[index] = _stages[index].copyWith(status: StageStatus.running);
      notifyListeners();

      await _delay(stepDuration);
      if (_disposed) return;

      final elapsed = DateTime.now().difference(startedAt).inMilliseconds;

      if (failAtStageId == _stages[index].id) {
        _stages[index] = _stages[index].copyWith(
          status: StageStatus.failed,
          durationMs: elapsed,
        );
        _phase = PipelinePhase.failed;
        notifyListeners();
        return;
      }

      _stages[index] = _stages[index].copyWith(
        status: StageStatus.passed,
        durationMs: elapsed,
      );
      _completed++;
      notifyListeners();
    }

    if (_disposed) return;
    _phase = PipelinePhase.passed;
    notifyListeners();
  }

  void reset() {
    if (isRunning) return;

    _stages = [
      for (final stage in _initialStages)
        stage.copyWith(status: StageStatus.pending, durationMs: 0),
    ];
    _completed = 0;
    _phase = PipelinePhase.ready;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
