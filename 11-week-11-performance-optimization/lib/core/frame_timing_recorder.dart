// PEREKAM FRAME TIMING (Minggu 11).
//
// Menggunakan `SchedulerBinding.addTimingsCallback` agar angka performa berasal
// dari frame nyata, bukan perasaan "terasa lebih cepat". Berguna di build
// profile/release; di debug angkanya lebih tinggi karena overhead debug.
//
// File ini murni utilitas: tidak tahu widget atau fitur bisnis.

import 'package:flutter/scheduler.dart';

/// Satu frame yang tercatat.
class FrameSample {
  const FrameSample({
    required this.build,
    required this.raster,
    required this.total,
  });

  final Duration build;
  final Duration raster;
  final Duration total;

  double get buildMs => build.inMicroseconds / 1000;
  double get rasterMs => raster.inMicroseconds / 1000;
  double get totalMs => total.inMicroseconds / 1000;
}

/// Ringkasan statistik dari kumpulan frame.
class FrameStats {
  const FrameStats({
    required this.count,
    required this.avgBuildMs,
    required this.avgRasterMs,
    required this.avgTotalMs,
    required this.p90TotalMs,
    required this.jankCount,
  });

  final int count;
  final double avgBuildMs;
  final double avgRasterMs;
  final double avgTotalMs;
  final double p90TotalMs;
  final int jankCount;

  double get jankPercent => count == 0 ? 0 : jankCount / count * 100;

  static const FrameStats empty = FrameStats(
    count: 0,
    avgBuildMs: 0,
    avgRasterMs: 0,
    avgTotalMs: 0,
    p90TotalMs: 0,
    jankCount: 0,
  );

  /// Ambang 60 FPS. Frame di atas ambang dihitung jank.
  static const double budgetMs = 16.67;

  factory FrameStats.fromSamples(List<FrameSample> samples) {
    if (samples.isEmpty) return empty;
    final build = samples.map((s) => s.buildMs).toList()..sort();
    final raster = samples.map((s) => s.rasterMs).toList()..sort();
    final total = samples.map((s) => s.totalMs).toList()..sort();

    double avg(List<double> values) =>
        values.reduce((a, b) => a + b) / values.length;

    final p90Index = ((total.length - 1) * 0.9).round();
    final jank = samples.where((s) => s.totalMs > budgetMs).length;

    return FrameStats(
      count: samples.length,
      avgBuildMs: avg(build),
      avgRasterMs: avg(raster),
      avgTotalMs: avg(total),
      p90TotalMs: total[p90Index],
      jankCount: jank,
    );
  }
}

/// Merekam frame selama satu sesi pengukuran.
class FrameTimingRecorder {
  final List<FrameSample> _samples = <FrameSample>[];
  bool _recording = false;

  bool get isRecording => _recording;
  List<FrameSample> get samples => List.unmodifiable(_samples);
  FrameStats get stats => FrameStats.fromSamples(_samples);

  void start() {
    if (_recording) return;
    _samples.clear();
    _recording = true;
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
  }

  void stop() {
    if (!_recording) return;
    _recording = false;
    SchedulerBinding.instance.removeTimingsCallback(_onTimings);
  }

  void reset() {
    stop();
    _samples.clear();
  }

  void _onTimings(List<FrameTiming> timings) {
    for (final timing in timings) {
      _samples.add(
        FrameSample(
          build: timing.buildDuration,
          raster: timing.rasterDuration,
          total: timing.totalSpan,
        ),
      );
    }
  }

  /// Baris log untuk `adb logcat` / terminal, mengikuti gaya modul.
  String reportLine() {
    final s = stats;
    return 'FRAME count=${s.count} '
        'build=${s.avgBuildMs.toStringAsFixed(2)}ms '
        'raster=${s.avgRasterMs.toStringAsFixed(2)}ms '
        'total=${s.avgTotalMs.toStringAsFixed(2)}ms '
        'p90=${s.p90TotalMs.toStringAsFixed(2)}ms '
        'jank=${s.jankPercent.toStringAsFixed(1)}%';
  }
}
