import 'package:flutter_test/flutter_test.dart';
import 'package:week11_performance/core/frame_timing_recorder.dart';

FrameSample sample(double buildMs, double rasterMs, double totalMs) {
  return FrameSample(
    build: Duration(microseconds: (buildMs * 1000).round()),
    raster: Duration(microseconds: (rasterMs * 1000).round()),
    total: Duration(microseconds: (totalMs * 1000).round()),
  );
}

void main() {
  group('FrameStats', () {
    test('sampel kosong menghasilkan statistik nol', () {
      final stats = FrameStats.fromSamples(const []);
      expect(stats.count, 0);
      expect(stats.avgTotalMs, 0);
      expect(stats.jankPercent, 0);
    });

    test('rata-rata build, raster, dan total dihitung', () {
      final stats = FrameStats.fromSamples([sample(2, 4, 8), sample(4, 8, 12)]);
      expect(stats.count, 2);
      expect(stats.avgBuildMs, closeTo(3, 0.001));
      expect(stats.avgRasterMs, closeTo(6, 0.001));
      expect(stats.avgTotalMs, closeTo(10, 0.001));
    });

    test('jank menghitung frame di atas 16.67 ms', () {
      final stats = FrameStats.fromSamples([
        sample(1, 2, 10),
        sample(1, 2, 20),
        sample(1, 2, 30),
      ]);
      expect(stats.jankCount, 2);
      expect(stats.jankPercent, closeTo(66.666, 0.01));
    });

    test('p90 memakai sampel total terurut', () {
      final stats = FrameStats.fromSamples([
        for (var i = 1; i <= 10; i++) sample(1, 1, i.toDouble()),
      ]);
      // Indeks p90 = round((10-1)*0.9) = 8 -> nilai 9 ms.
      expect(stats.p90TotalMs, closeTo(9, 0.001));
    });
  });
}
