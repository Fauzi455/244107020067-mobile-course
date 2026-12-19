import 'package:material_ui/material_ui.dart';

import '../../core/release_version.dart';
import '../../core/triage_policy.dart';
import '../../data/release_snapshot.dart';
import '../theme/palette.dart';
import 'triage_visuals.dart';

/// Menampilkan lembar detail keputusan triage.
Future<void> showTriageDetailSheet(
  BuildContext context, {
  required TriageDecision decision,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _TriageSheet(decision: decision),
  );
}

class _TriageSheet extends StatelessWidget {
  const _TriageSheet({required this.decision});

  final TriageDecision decision;

  @override
  Widget build(BuildContext context) {
    final visual = triageVisual(decision.status);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.84;

    return Container(
      key: const Key('triage-sheet'),
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: const BoxDecoration(
        color: Palette.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: Palette.line,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: visual.soft,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(visual.icon, color: visual.accent, size: 23),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Detail triage beta',
                        style: TextStyle(
                          color: Palette.ink,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${currentCandidate.label} · ${currentCandidate.betaTag(1)}',
                        style: const TextStyle(
                          color: Palette.muted,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  key: const Key('close-triage-sheet'),
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: 'Tutup',
                  icon: const Icon(Icons.close_rounded, color: Palette.slate),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: visual.soft,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: visual.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    decision.title,
                    style: TextStyle(
                      color: visual.accent,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    decision.summary,
                    style: const TextStyle(
                      color: Palette.slate,
                      fontSize: 11.5,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const _SheetHeading(
              icon: Icons.fact_check_outlined,
              title: 'Bukti yang masih kurang',
            ),
            const SizedBox(height: 7),
            for (final reason in decision.reasons)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.radio_button_unchecked_rounded,
                      color: visual.accent,
                      size: 15,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        reason,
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
            const SizedBox(height: 8),
            const _SheetHeading(
              icon: Icons.route_rounded,
              title: 'Langkah berikutnya',
            ),
            const SizedBox(height: 7),
            for (var i = 0; i < nextReleaseSteps.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 18,
                      height: 18,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: Palette.primarySoft,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(
                          color: Palette.primaryDark,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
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
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
              decoration: BoxDecoration(
                color: Palette.background,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: Palette.line),
              ),
              child: const Text(
                'Keputusan ini tidak mengklaim dashboard Firebase atau '
                'distribusi yang belum benar-benar dijalankan. Bukti lengkap '
                'ada di docs/release-report.md.',
                style: TextStyle(
                  color: Palette.muted,
                  fontSize: 10.5,
                  height: 1.38,
                ),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton(
              key: const Key('close-triage-sheet-button'),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Tutup'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetHeading extends StatelessWidget {
  const _SheetHeading({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Palette.primary, size: 16),
        const SizedBox(width: 6),
        Text(
          title,
          style: const TextStyle(
            color: Palette.ink,
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
