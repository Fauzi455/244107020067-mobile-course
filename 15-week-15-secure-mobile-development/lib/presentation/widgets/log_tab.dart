import 'package:material_ui/material_ui.dart';

import '../../core/log_redactor.dart';
import '../../data/demo_log_samples.dart';
import '../../domain/log_console_controller.dart';
import '../theme/palette.dart';
import 'common.dart';

class LogTab extends StatelessWidget {
  const LogTab({super.key, required this.controller});

  final LogConsoleController controller;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final result = controller.result;
          return SingleChildScrollView(
            key: const PageStorageKey<String>('log-scroll'),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const TabHeader(
                  eyebrow: 'PRAKTIKUM 3 - REDAKSI LOG',
                  title: 'Log aman',
                  subtitle: 'Setiap pesan melewati LogRedactor sebelum disimpan atau ditampilkan.',
                ),
                SurfaceCard(
                  color: AmanahColors.panelAlt.withValues(alpha: 0.7),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AmanahColors.mint.withValues(alpha: 0.13),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Icon(
                          Icons.bug_report_outlined,
                          color: AmanahColors.mint,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 11),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Log verbose nonaktif di release',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'SafeLog hanya menulis ke log sistem saat kDebugMode. Buffer UI selalu berisi teks yang sudah diredaksi.',
                              style: TextStyle(
                                color: AmanahColors.muted,
                                fontSize: 10.8,
                                height: 1.38,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Kontrol demo redaksi',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Semua contoh memakai data sintetis: NIK nol, nomor 0800, domain example.test, token DEMO_.',
                        style: TextStyle(
                          color: AmanahColors.muted,
                          fontSize: 10.8,
                          height: 1.36,
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        key: const Key('redact-log-button'),
                        onPressed: controller.redactSample,
                        icon: const Icon(Icons.auto_fix_high_rounded),
                        label: const Text('Redaksi contoh sintetis'),
                      ),
                      const SizedBox(height: 9),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              key: const Key('load-log-button'),
                              onPressed: controller.loadSample,
                              icon: const Icon(
                                Icons.description_outlined,
                                size: 17,
                              ),
                              label: const Text('Muat mentah'),
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: OutlinedButton.icon(
                              key: const Key('clear-log-button'),
                              onPressed: controller.clear,
                              icon: const Icon(
                                Icons.cleaning_services_outlined,
                                size: 17,
                              ),
                              label: const Text('Bersihkan'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (result != null) ...[
                  const SizedBox(height: 12),
                  SurfaceCard(
                    color: AmanahColors.mint.withValues(alpha: 0.08),
                    borderColor: AmanahColors.mint.withValues(alpha: 0.4),
                    padding: const EdgeInsets.all(13),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.verified_user_rounded,
                          color: AmanahColors.mint,
                          size: 20,
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            '${result.count} nilai disamarkan dari 6 baris contoh sintetis',
                            style: const TextStyle(
                              fontSize: 11.8,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  CodePanel(
                    label: 'SESUDAH - HASIL REDAKSI',
                    text: result.text,
                    accent: AmanahColors.mint,
                    maxHeight: 190,
                  ),
                  const SizedBox(height: 10),
                  CodePanel(
                    label: 'SEBELUM - CONTOH MENTAH (SINTETIS)',
                    text: controller.rawSample,
                    accent: AmanahColors.amber,
                    maxHeight: 150,
                  ),
                ] else if (controller.sampleLoaded) ...[
                  const SizedBox(height: 10),
                  CodePanel(
                    label: 'CONTOH MENTAH (SINTETIS) - BELUM DIREDAKSI',
                    text: controller.rawSample,
                    accent: AmanahColors.amber,
                  ),
                ],
                const SectionHeading('Pola yang disamarkan'),
                SurfaceCard(
                  child: Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: [
                      for (final label in LogRedactor.ruleLabels)
                        StatusChip(label: label, color: AmanahColors.blue),
                    ],
                  ),
                ),
                SectionHeading(
                  'Buffer log aman',
                  trailing: '${controller.audit.length} entri',
                ),
                if (controller.audit.isEmpty)
                  const SurfaceCard(
                    child: Text(
                      'Belum ada entri. Tekan "Redaksi contoh sintetis" untuk mengisi buffer dengan ringkasan aman.',
                      style: TextStyle(
                        color: AmanahColors.muted,
                        fontSize: 11.3,
                        height: 1.4,
                      ),
                    ),
                  )
                else
                  SurfaceCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Column(
                      children: [
                        for (final entry in controller.audit.take(4))
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                StatusChip(
                                  label: entry.level,
                                  color: AmanahColors.mint,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    entry.message,
                                    style: const TextStyle(
                                      fontSize: 11.2,
                                      height: 1.35,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  entry.timeLabel,
                                  style: const TextStyle(
                                    color: AmanahColors.muted,
                                    fontSize: 10,
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                const SectionHeading('Privasi & retensi'),
                const SurfaceCard(
                  color: AmanahColors.inkSoft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BulletRow(
                        'Data minimization: hanya contoh sintetis yang diproses; tidak ada data pribadi asli.',
                      ),
                      BulletRow(
                        'Buffer log hidup di memori sesi dan hilang saat aplikasi ditutup; tidak ada retensi permanen.',
                      ),
                      BulletRow(
                        'Tidak ada penyalinan token ke clipboard dan tidak ada URL bertanda tangan yang ditampilkan utuh.',
                      ),
                      BulletRow(
                        'Log yang akan dibagikan ke AI wajib melewati LogRedactor terlebih dahulu.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  DemoLogSamples.syntheticNote.join(' '),
                  style: const TextStyle(
                    color: AmanahColors.muted,
                    fontSize: 10.3,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
