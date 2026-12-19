import 'package:material_ui/material_ui.dart';

import '../../core/telemetry_entry.dart';
import '../../domain/telemetry_controller.dart';
import '../theme/palette.dart';

/// Tab kedua: status monitoring, aksi uji telemetri, dan log lokal.
class TelemetryTab extends StatelessWidget {
  const TelemetryTab({super.key, required this.telemetry});

  final TelemetryController telemetry;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: telemetry,
      builder: (context, _) {
        final entries = telemetry.entries;
        return SingleChildScrollView(
          key: const Key('telemetry-scroll'),
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ModeCard(telemetry: telemetry),
              const SizedBox(height: 12),
              _ActionsCard(
                telemetry: telemetry,
                onSendEvent: () => _sendEvent(context),
                onSendNonFatal: () => _sendNonFatal(context),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text(
                    'Log lokal',
                    style: TextStyle(
                      color: Palette.ink,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Palette.infoSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${entries.length} entri',
                      style: const TextStyle(
                        color: Palette.info,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (entries.isEmpty)
                const _EmptyLogCard()
              else
                for (var i = 0; i < entries.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _LogEntryCard(
                      key: Key('log-entry-$i'),
                      entry: entries[i],
                    ),
                  ),
              const SizedBox(height: 6),
              const _PrivacyCard(),
            ],
          ),
        );
      },
    );
  }

  Future<void> _sendEvent(BuildContext context) async {
    await telemetry.sendBetaFeedback();
    if (!context.mounted) return;
    final message = telemetry.isFirebaseMode
        ? 'beta_feedback_sent dikirim ke Firebase Analytics.'
        : 'beta_feedback_sent dicatat di log lokal.';
    _showSnack(context, message);
  }

  Future<void> _sendNonFatal(BuildContext context) async {
    await telemetry.recordTestNonFatal();
    if (!context.mounted) return;
    final message = telemetry.isFirebaseMode
        ? 'Error non-fatal diantrekan ke Firebase Crashlytics.'
        : 'Error non-fatal uji dicatat di log lokal.';
    _showSnack(context, message);
  }

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 4)),
      );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({required this.telemetry});

  final TelemetryController telemetry;

  @override
  Widget build(BuildContext context) {
    final firebase = telemetry.isFirebaseMode;
    final iconBackground = firebase ? Palette.successSoft : Palette.warningSoft;
    final iconColor = firebase ? Palette.success : Palette.warning;
    final badgeBackground = firebase
        ? Palette.successSoft
        : Palette.warningSoft;
    final badgeColor = firebase ? Palette.success : Palette.warning;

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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  firebase ? Icons.cloud_done_rounded : Icons.cloud_off_rounded,
                  color: iconColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            firebase ? 'Firebase aktif' : 'Mode log lokal',
                            style: const TextStyle(
                              color: Palette.ink,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Container(
                          key: const Key('monitoring-mode-badge'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: badgeBackground,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            firebase ? 'FIREBASE' : 'LOKAL',
                            style: TextStyle(
                              color: badgeColor,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      firebase
                          ? 'Analytics dan Crashlytics siap menerima event '
                                'serta error dari build ini.'
                          : 'Firebase belum terkonfigurasi di lingkungan ini. '
                                'Event dan error disimpan di memori untuk '
                                'demonstrasi dan tidak dikirim ke dashboard.',
                      style: const TextStyle(
                        color: Palette.slate,
                        fontSize: 11.5,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: Palette.background,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Palette.line),
            ),
            child: const Text(
              'Gateway terpasang: firebase_core · firebase_analytics · '
              'firebase_crashlytics. Konfigurasi dibuat lewat '
              'flutterfire configure dan tidak disimpan di repo.',
              style: TextStyle(
                color: Palette.muted,
                fontSize: 10,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionsCard extends StatelessWidget {
  const _ActionsCard({
    required this.telemetry,
    required this.onSendEvent,
    required this.onSendNonFatal,
  });

  final TelemetryController telemetry;
  final VoidCallback onSendEvent;
  final VoidCallback onSendNonFatal;

  @override
  Widget build(BuildContext context) {
    final entries = telemetry.entries;
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Palette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(Icons.science_rounded, color: Palette.primary, size: 18),
              SizedBox(width: 7),
              Text(
                'Uji telemetri',
                style: TextStyle(
                  color: Palette.ink,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Dua aksi non-sensitif untuk membuktikan alur event dan error.',
            style: TextStyle(color: Palette.muted, fontSize: 11.5),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            key: const Key('send-event-button'),
            onPressed: onSendEvent,
            icon: const Icon(Icons.bolt_rounded, size: 18),
            label: const Text('Kirim event beta_feedback_sent'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const Key('send-nonfatal-button'),
            onPressed: onSendNonFatal,
            icon: const Icon(Icons.error_outline_rounded, size: 18),
            label: const Text('Catat error non-fatal uji'),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${entries.length} catatan di memori sesi ini',
                  style: const TextStyle(
                    color: Palette.muted,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton(
                key: const Key('clear-telemetry-button'),
                onPressed: entries.isEmpty ? null : telemetry.clearLog,
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 32),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Text('Bersihkan'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyLogCard extends StatelessWidget {
  const _EmptyLogCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('telemetry-empty'),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: Palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Palette.line),
      ),
      child: const Row(
        children: [
          Icon(Icons.inbox_rounded, color: Palette.muted, size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Belum ada catatan. Tekan salah satu tombol uji di atas.',
              style: TextStyle(
                color: Palette.muted,
                fontSize: 11.5,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LogEntryCard extends StatelessWidget {
  const _LogEntryCard({super.key, required this.entry});

  final TelemetryEntry entry;

  @override
  Widget build(BuildContext context) {
    final colors = _kindColors(entry.kind);
    final parameters = entry.parameters.entries
        .map((item) => '${item.key}=${item.value}')
        .join(' · ');

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Palette.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Palette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: colors.$2,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  entry.kind.label,
                  style: TextStyle(
                    color: colors.$1,
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(width: 7),
              Text(
                'v${entry.version}',
                style: const TextStyle(
                  color: Palette.muted,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                _formatTime(entry.timestamp),
                style: const TextStyle(
                  color: Palette.muted,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            entry.name,
            style: const TextStyle(
              color: Palette.ink,
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (entry.message != null) ...[
            const SizedBox(height: 3),
            Text(
              entry.message!,
              style: const TextStyle(
                color: Palette.slate,
                fontSize: 11.5,
                height: 1.35,
              ),
            ),
          ],
          if (parameters.isNotEmpty) ...[
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: Palette.background,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                parameters,
                style: const TextStyle(
                  color: Palette.primaryDark,
                  fontSize: 10,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  (Color, Color) _kindColors(TelemetryKind kind) => switch (kind) {
    TelemetryKind.system => (Palette.slate, const Color(0xFFF1F5F9)),
    TelemetryKind.event => (Palette.info, Palette.infoSoft),
    TelemetryKind.nonFatal => (Palette.warning, Palette.warningSoft),
    TelemetryKind.fatal => (Palette.danger, Palette.dangerSoft),
  };

  String _formatTime(DateTime timestamp) {
    final h = timestamp.hour.toString().padLeft(2, '0');
    final m = timestamp.minute.toString().padLeft(2, '0');
    final s = timestamp.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }
}

class _PrivacyCard extends StatelessWidget {
  const _PrivacyCard();

  static const _forbidden = <String>[
    'email',
    'token',
    'password',
    'isi catatan',
    'NIK',
    'nomor HP',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('privacy-note'),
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
              Icon(Icons.privacy_tip_rounded, color: Palette.success, size: 17),
              SizedBox(width: 7),
              Text(
                'Yang tidak ikut terkirim',
                style: TextStyle(
                  color: Palette.ink,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final item in _forbidden)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Palette.background,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: Palette.line),
                  ),
                  child: Text(
                    'tanpa $item',
                    style: const TextStyle(
                      color: Palette.slate,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 9),
          const Text(
            'Payload event hanya membawa screen_name. Error uji hanya '
            'berupa pesan buatan tanpa data pengguna; parameter sensitif '
            'dibuang oleh TelemetrySanitizer sebelum dikirim.',
            style: TextStyle(color: Palette.muted, fontSize: 11, height: 1.4),
          ),
        ],
      ),
    );
  }
}
