// HALAMAN Performa (Minggu 11).
//
// Halaman ini adalah alat ukur in-app: ia merender daftar panjang dalam dua
// mode (naif vs teroptimasi), merekam `FrameTiming` nyata, lalu menampilkan
// chart dan tabel metrik. Tujuannya agar klaim "lebih cepat" punya angka.
//
// Tidak ada logika bisnis di sini. Semua data benchmark adalah data sintetis
// yang deterministik supaya perbandingan before/after adil.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/frame_timing_recorder.dart';

class PerformancePage extends ConsumerStatefulWidget {
  const PerformancePage({super.key});

  @override
  ConsumerState<PerformancePage> createState() => _PerformancePageState();
}

class _PerformancePageState extends ConsumerState<PerformancePage> {
  final FrameTimingRecorder _recorder = FrameTimingRecorder();
  final ScrollController _scroll = ScrollController();

  static final List<_RowData> _rows = List<_RowData>.generate(
    600,
    (i) => _RowData(
      index: i,
      title: 'Baris ${i + 1}',
      subtitle: 'Data sintetis untuk benchmark',
    ),
  );

  bool _optimized = true;
  bool _running = false;
  final Map<bool, FrameStats> _results = <bool, FrameStats>{};

  @override
  void dispose() {
    _recorder.stop();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _runBenchmark() async {
    if (_running) return;
    setState(() => _running = true);

    // Beri waktu UI tenang sebelum pengukuran.
    await Future<void>.delayed(const Duration(milliseconds: 400));
    _recorder.reset();
    _recorder.start();

    if (_scroll.hasClients) {
      _scroll.jumpTo(0);
      await Future<void>.delayed(const Duration(milliseconds: 200));
      await _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 2200),
        curve: Curves.linear,
      );
      await _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 1200),
        curve: Curves.linear,
      );
    }

    await Future<void>.delayed(const Duration(milliseconds: 300));
    _recorder.stop();
    final stats = _recorder.stats;
    // Baris ini muncul di `adb logcat -s flutter` / terminal.
    debugPrint(_recorder.reportLine());

    if (!mounted) return;
    setState(() {
      _results[_optimized] = stats;
      _running = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final stats = _results[_optimized];
    final before = _results[false];
    final after = _results[true];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Performa'),
        actions: [
          IconButton(
            key: const Key('perf-reset'),
            tooltip: 'Hapus hasil',
            onPressed: _running
                ? null
                : () => setState(() {
                    _results.clear();
                    _recorder.reset();
                  }),
            icon: const Icon(Icons.restart_alt),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Benchmark FrameTiming',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Bandingkan daftar 600 baris: mode naif membangun semua '
                      'item sekaligus, mode optimasi memakai ListView.builder, '
                      'itemExtent, dan RepaintBoundary.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 10),
                    SegmentedButton<bool>(
                      key: const Key('perf-mode'),
                      segments: const [
                        ButtonSegment(
                          value: false,
                          label: Text('Sebelum'),
                          icon: Icon(Icons.speed),
                        ),
                        ButtonSegment(
                          value: true,
                          label: Text('Sesudah'),
                          icon: Icon(Icons.rocket_launch),
                        ),
                      ],
                      selected: {_optimized},
                      onSelectionChanged: _running
                          ? null
                          : (value) => setState(() => _optimized = value.first),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        FilledButton.icon(
                          key: const Key('perf-run'),
                          onPressed: _running ? null : _runBenchmark,
                          icon: _running
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.play_arrow),
                          label: Text(_running ? 'Mengukur...' : 'Mulai ukur'),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _optimized
                                ? 'Mode: builder + itemExtent + RepaintBoundary'
                                : 'Mode: ListView(children: 600 item)',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (stats != null)
            _MetricsCard(stats: stats, samples: _recorder.samples)
          else
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Card(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Belum ada data. Pilih mode lalu ketuk "Mulai ukur".',
                  ),
                ),
              ),
            ),
          if (before != null && after != null)
            _ComparisonCard(before: before, after: after),
          Expanded(
            child: _optimized
                ? ListView.builder(
                    key: const Key('perf-list-optimized'),
                    controller: _scroll,
                    itemExtent: 64,
                    itemCount: _rows.length,
                    itemBuilder: (context, index) => RepaintBoundary(
                      child: _BenchmarkRow(data: _rows[index]),
                    ),
                  )
                : ListView(
                    key: const Key('perf-list-naive'),
                    controller: _scroll,
                    children: [
                      for (final row in _rows) _BenchmarkRow(data: row),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _RowData {
  const _RowData({
    required this.index,
    required this.title,
    required this.subtitle,
  });

  final int index;
  final String title;
  final String subtitle;
}

class _BenchmarkRow extends StatelessWidget {
  const _BenchmarkRow({required this.data});

  final _RowData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      dense: true,
      leading: CircleAvatar(
        radius: 16,
        backgroundColor: theme.colorScheme.primaryContainer,
        child: Text('${data.index + 1}', style: theme.textTheme.labelSmall),
      ),
      title: Text(data.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        data.subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: const Icon(Icons.chevron_right, size: 18),
    );
  }
}

class _MetricsCard extends StatelessWidget {
  const _MetricsCard({required this.stats, required this.samples});

  final FrameStats stats;
  final List<FrameSample> samples;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Hasil pengukuran', style: theme.textTheme.titleSmall),
                const Spacer(),
                Text('${stats.count} frame', style: theme.textTheme.labelSmall),
              ],
            ),
            const SizedBox(height: 6),
            _FrameChart(samples: samples),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                _MetricChip(
                  label: 'build',
                  value: '${stats.avgBuildMs.toStringAsFixed(2)} ms',
                ),
                _MetricChip(
                  label: 'raster',
                  value: '${stats.avgRasterMs.toStringAsFixed(2)} ms',
                ),
                _MetricChip(
                  label: 'total',
                  value: '${stats.avgTotalMs.toStringAsFixed(2)} ms',
                ),
                _MetricChip(
                  label: 'p90',
                  value: '${stats.p90TotalMs.toStringAsFixed(2)} ms',
                ),
                _MetricChip(
                  label: 'jank',
                  value: '${stats.jankPercent.toStringAsFixed(1)}%',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$label $value',
        style: theme.textTheme.labelSmall?.copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class _FrameChart extends StatelessWidget {
  const _FrameChart({required this.samples});

  final List<FrameSample> samples;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: CustomPaint(
        painter: _FrameChartPainter(
          samples: samples.length > 80
              ? samples.sublist(samples.length - 80)
              : samples,
          budgetMs: FrameStats.budgetMs,
        ),
      ),
    );
  }
}

class _FrameChartPainter extends CustomPainter {
  _FrameChartPainter({required this.samples, required this.budgetMs});

  final List<FrameSample> samples;
  final double budgetMs;

  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()..color = const Color(0xFFE7E0EC);
    canvas.drawRect(Offset.zero & size, background);
    if (samples.isEmpty) return;

    final maxMs = samples
        .map((s) => s.totalMs)
        .fold<double>(budgetMs, (a, b) => a > b ? a : b);
    final barWidth = size.width / samples.length;

    for (var i = 0; i < samples.length; i++) {
      final total = samples[i].totalMs;
      final ratio = (total / maxMs).clamp(0.0, 1.0);
      final height = (size.height * ratio).clamp(2.0, size.height);
      final color = total <= budgetMs
          ? const Color(0xFF2E7D32)
          : total <= budgetMs * 2
          ? const Color(0xFFF9A825)
          : const Color(0xFFC62828);
      final paint = Paint()..color = color;
      canvas.drawRect(
        Rect.fromLTWH(
          i * barWidth,
          size.height - height,
          barWidth > 2 ? barWidth - 1 : barWidth,
          height,
        ),
        paint,
      );
    }

    // Garis anggaran 16,67 ms.
    final budgetY = size.height - size.height * (budgetMs / maxMs);
    final line = Paint()
      ..color = const Color(0xFF1B1B1F)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, budgetY), Offset(size.width, budgetY), line);
  }

  @override
  bool shouldRepaint(covariant _FrameChartPainter oldDelegate) {
    return oldDelegate.samples != samples || oldDelegate.budgetMs != budgetMs;
  }
}

class _ComparisonCard extends StatelessWidget {
  const _ComparisonCard({required this.before, required this.after});

  final FrameStats before;
  final FrameStats after;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    String pct(double b, double a) {
      if (b == 0) return '-';
      final delta = (a - b) / b * 100;
      return '${delta >= 0 ? '+' : ''}${delta.toStringAsFixed(1)}%';
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Before vs After', style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            _compareRow('raster', before.avgRasterMs, after.avgRasterMs, pct),
            _compareRow('total', before.avgTotalMs, after.avgTotalMs, pct),
            _compareRow('p90', before.p90TotalMs, after.p90TotalMs, pct),
            _compareRow('jank %', before.jankPercent, after.jankPercent, pct),
          ],
        ),
      ),
    );
  }

  Widget _compareRow(
    String label,
    double beforeValue,
    double afterValue,
    String Function(double, double) pct,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Row(
        children: [
          SizedBox(width: 56, child: Text(label)),
          Text(beforeValue.toStringAsFixed(2)),
          const SizedBox(width: 6),
          const Icon(Icons.arrow_forward, size: 14),
          const SizedBox(width: 6),
          Text(
            afterValue.toStringAsFixed(2),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const Spacer(),
          Text(pct(beforeValue, afterValue)),
        ],
      ),
    );
  }
}
