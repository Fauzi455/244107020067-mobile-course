import 'package:material_ui/material_ui.dart';

import '../../core/release_version.dart';
import '../../core/triage_policy.dart';
import '../../data/release_snapshot.dart';
import '../../domain/telemetry_controller.dart';
import '../theme/palette.dart';
import 'triage_sheet.dart';
import 'triage_visuals.dart';

/// Tab ketiga: keputusan triage, ringkasan log lokal, dan contoh log AI.
class TriageTab extends StatelessWidget {
  const TriageTab({super.key, required this.telemetry});

  final TelemetryController telemetry;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: telemetry,
      builder: (context, _) {
        final decision = telemetry.triageDecision;
        final visual = triageVisual(decision.status);

        return SingleChildScrollView(
          key: const Key('triage-scroll'),
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _DecisionCard(
                decision: decision,
                visual: visual,
                onShowDetail: () =>
                    showTriageDetailSheet(context, decision: decision),
              ),
              const SizedBox(height: 16),
              const Text(
                'Ringkasan log lokal',
                style: TextStyle(
                  color: Palette.ink,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 3),
              const Text(
                'Dihitung dari log lokal sesi ini, bukan dashboard Firebase.',
                style: TextStyle(
                  color: Palette.muted,
                  fontSize: 11.5,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 9),
              Row(
                children: [
                  Expanded(
                    child: _MetricTile(
                      key: const Key('metric-events'),
                      valueKey: const Key('metric-events-value'),
                      label: 'Event',
                      value: telemetry.eventCount,
                      icon: Icons.bolt_rounded,
                      color: Palette.info,
                      soft: Palette.infoSoft,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _MetricTile(
                      key: const Key('metric-nonfatal'),
                      valueKey: const Key('metric-nonfatal-value'),
                      label: 'Non-fatal',
                      value: telemetry.nonFatalCount,
                      icon: Icons.warning_amber_rounded,
                      color: Palette.warning,
                      soft: Palette.warningSoft,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _MetricTile(
                      key: const Key('metric-fatal'),
                      valueKey: const Key('metric-fatal-value'),
                      label: 'Fatal',
                      value: telemetry.fatalCount,
                      icon: Icons.heart_broken_rounded,
                      color: Palette.danger,
                      soft: Palette.dangerSoft,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const _AiLogCard(),
              const SizedBox(height: 12),
              const _NextStepsCard(),
              const SizedBox(height: 12),
              const _LimitationsCard(),
            ],
          ),
        );
      },
    );
  }
}

class _DecisionCard extends StatelessWidget {
  const _DecisionCard({
    required this.decision,
    required this.visual,
    required this.onShowDetail,
  });

  final TriageDecision decision;
  final TriageVisual visual;
  final VoidCallback onShowDetail;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('triage-decision-card'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: visual.soft,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: visual.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Palette.surface,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(visual.icon, color: visual.accent, size: 23),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'KEPUTUSAN TRIAGE',
                      style: TextStyle(
                        color: visual.accent,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      decision.title,
                      key: const Key('triage-decision-title'),
                      style: const TextStyle(
                        color: Palette.ink,
                        fontSize: 17.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                        height: 1.15,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            decision.summary,
            style: const TextStyle(
              color: Palette.slate,
              fontSize: 11.5,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          for (final reason in decision.reasons)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.error_outline_rounded,
                      color: visual.accent,
                      size: 14,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      reason,
                      style: const TextStyle(
                        color: Palette.slate,
                        fontSize: 11.5,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 4),
          OutlinedButton.icon(
            key: const Key('triage-detail-button'),
            onPressed: onShowDetail,
            style: OutlinedButton.styleFrom(backgroundColor: Palette.surface),
            icon: const Icon(Icons.article_outlined, size: 18),
            label: const Text('Lihat detail keputusan'),
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    super.key,
    required this.valueKey,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.soft,
  });

  final Key valueKey;
  final String label;
  final int value;
  final IconData icon;
  final Color color;
  final Color soft;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
      decoration: BoxDecoration(
        color: Palette.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Palette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: soft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(height: 9),
          Text(
            '$value',
            key: valueKey,
            style: const TextStyle(
              color: Palette.ink,
              fontSize: 21,
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(
              color: Palette.muted,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _AiLogCard extends StatelessWidget {
  const _AiLogCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('ai-log-card'),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Palette.navy,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x221E293B),
            blurRadius: 14,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                color: Color(0xFFFDBA74),
                size: 17,
              ),
              const SizedBox(width: 7),
              const Expanded(
                child: Text(
                  'Log tersamarkan untuk AI',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0x3322C55E),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'REDACTED',
                  style: TextStyle(
                    color: Color(0xFF86EFAC),
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFF0B1220),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: const Color(0xFF243049)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final line in sampleSanitizedLog)
                  Text(
                    line,
                    style: const TextStyle(
                      color: Color(0xFFD6E2F5),
                      fontSize: 10.5,
                      fontFamily: 'monospace',
                      height: 1.6,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 9),
          const Text(
            'Sebelum dibagikan ke AI, email, token, dan ID instalasi dihapus '
            'oleh TelemetrySanitizer.redactForAi. Contoh di atas hanya '
            'ilustrasi log tersamarkan.',
            style: TextStyle(
              color: Color(0xFFCBD5E1),
              fontSize: 10.5,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _NextStepsCard extends StatelessWidget {
  const _NextStepsCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Palette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.route_rounded, color: Palette.primary, size: 17),
              SizedBox(width: 7),
              Text(
                'Langkah sebelum memperluas beta',
                style: TextStyle(
                  color: Palette.ink,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < nextReleaseSteps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Palette.primarySoft,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${i + 1}',
                      style: const TextStyle(
                        color: Palette.primaryDark,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      nextReleaseSteps[i],
                      style: const TextStyle(
                        color: Palette.slate,
                        fontSize: 11.5,
                        height: 1.38,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _LimitationsCard extends StatelessWidget {
  const _LimitationsCard();

  static const _items = <String>[
    'Firebase belum terkonfigurasi — belum ada bukti dashboard nyata.',
    'Tidak ada perangkat atau emulator terhubung — distribusi dan uji '
        'perangkat belum dijalankan.',
    'Artefak masih memakai debug signing — belum layak untuk Play Store.',
    'Log lokal hanya di memori dan hilang saat aplikasi ditutup.',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Palette.primaryBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: Palette.warning,
                size: 17,
              ),
              SizedBox(width: 7),
              Text(
                'Risiko & keterbatasan',
                style: TextStyle(
                  color: Palette.ink,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          for (final item in _items)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 5),
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      color: Palette.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(
                        color: Palette.slate,
                        fontSize: 11.5,
                        height: 1.38,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 2),
          Text(
            'Laporan lengkap: docs/release-report.md · kandidat '
            '${currentCandidate.label}.',
            style: const TextStyle(
              color: Palette.muted,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
