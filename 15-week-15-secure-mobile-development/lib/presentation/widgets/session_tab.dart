import 'package:material_ui/material_ui.dart';

import '../../core/screen_guard.dart';
import '../../domain/session_controller.dart';
import '../theme/palette.dart';
import 'common.dart';

class SessionTab extends StatelessWidget {
  const SessionTab({
    super.key,
    required this.controller,
    required this.screenGuard,
    required this.secureScreenActive,
  });

  final SessionController controller;
  final ScreenGuard screenGuard;
  final bool secureScreenActive;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          return SingleChildScrollView(
            key: const PageStorageKey<String>('session-scroll'),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const TabHeader(
                  eyebrow: 'PRAKTIKUM 2 - SECURE STORAGE',
                  title: 'Sesi aman',
                  subtitle: 'Token disimpan di vault terenkripsi dan dihapus saat logout. Tidak ada SharedPreferences.',
                ),
                _VaultCard(controller: controller),
                const SizedBox(height: 12),
                _TokenCard(controller: controller),
                const SizedBox(height: 14),
                FilledButton.icon(
                  key: const Key('save-session-button'),
                  onPressed: controller.busy
                      ? null
                      : controller.createDemoSession,
                  icon: const Icon(Icons.add_moderator_outlined),
                  label: Text(
                    controller.busy ? 'Memproses vault...' : 'Simpan sesi demo',
                  ),
                ),
                const SizedBox(height: 9),
                OutlinedButton.icon(
                  key: const Key('rotate-session-button'),
                  onPressed: controller.busy ? null : controller.rotateToken,
                  icon: const Icon(Icons.autorenew_rounded),
                  label: const Text('Rotasi token'),
                ),
                const SizedBox(height: 5),
                TextButton.icon(
                  key: const Key('logout-session-button'),
                  onPressed: controller.busy ? null : controller.logout,
                  icon: const Icon(Icons.logout_rounded, size: 17),
                  style: TextButton.styleFrom(
                    foregroundColor: AmanahColors.danger,
                    minimumSize: const Size.fromHeight(40),
                  ),
                  label: const Text('Logout & hapus token'),
                ),
                if (controller.error != null) ...[
                  const SizedBox(height: 8),
                  SurfaceCard(
                    color: AmanahColors.danger.withValues(alpha: 0.1),
                    borderColor: AmanahColors.danger.withValues(alpha: 0.45),
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          color: AmanahColors.danger,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            controller.error!,
                            style: const TextStyle(
                              color: AmanahColors.danger,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                _ScreenGuardCard(
                  screenGuard: screenGuard,
                  active: secureScreenActive,
                ),
                SectionHeading(
                  'Jejak audit sesi',
                  trailing: '${controller.audit.length} entri',
                ),
                _AuditCard(controller: controller),
                const SectionHeading('Prinsip yang diterapkan'),
                const _PrinciplesCard(),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _VaultCard extends StatelessWidget {
  const _VaultCard({required this.controller});

  final SessionController controller;

  @override
  Widget build(BuildContext context) {
    final device = controller.isDeviceSecureStorage;
    final tone = device ? AmanahColors.mint : AmanahColors.amber;
    return SurfaceCard(
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: tone.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  device ? Icons.lock_rounded : Icons.memory_rounded,
                  color: tone,
                  size: 22,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Vault sesi',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      controller.storageLabel,
                      style: const TextStyle(
                        color: AmanahColors.muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              StatusChip(label: device ? 'PERANGKAT' : 'DEMO WEB', color: tone),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AmanahColors.border),
          const SizedBox(height: 8),
          InfoRow(label: 'Backend', value: controller.modeLabel),
          InfoRow(
            label: 'Status sesi',
            value: controller.hasSession
                ? 'Tersimpan & terverifikasi'
                : 'Belum ada sesi',
            valueColor: controller.hasSession
                ? AmanahColors.mint
                : AmanahColors.amber,
          ),
          const InfoRow(label: 'Tujuan', value: 'Demo siklus hidup token'),
        ],
      ),
    );
  }
}

class _TokenCard extends StatelessWidget {
  const _TokenCard({required this.controller});

  final SessionController controller;

  @override
  Widget build(BuildContext context) {
    if (!controller.hasSession) {
      return SurfaceCard(
        color: AmanahColors.inkSoft,
        borderColor: AmanahColors.border.withValues(alpha: 0.8),
        child: const Column(
          children: [
            Icon(Icons.key_off_rounded, color: AmanahColors.muted, size: 30),
            SizedBox(height: 9),
            Text(
              'Belum ada sesi demo',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 5),
            Text(
              'Tekan "Simpan sesi demo" untuk membuat token sintetis. Nilai token utuh tidak pernah ditampilkan di layar atau log.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AmanahColors.muted,
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ],
        ),
      );
    }

    return SurfaceCard(
      borderColor: AmanahColors.mint.withValues(alpha: 0.4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Token sesi tersimpan',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                ),
              ),
              StatusChip(
                label: 'TERVERIFIKASI',
                color: AmanahColors.mint,
                icon: Icons.verified_rounded,
              ),
            ],
          ),
          const SizedBox(height: 10),
          InfoRow(
            label: 'Access token',
            value: controller.accessMasked,
            mono: true,
          ),
          InfoRow(
            label: 'Refresh token',
            value: controller.refreshMasked,
            mono: true,
          ),
          const SizedBox(height: 4),
          const Divider(height: 1, color: AmanahColors.border),
          const SizedBox(height: 6),
          InfoRow(label: 'Diterbitkan', value: controller.issuedAtLabel),
          InfoRow(
            label: 'Access kedaluwarsa',
            value: controller.accessExpiresLabel,
          ),
          const SizedBox(height: 8),
          const Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              StatusChip(
                label: 'Access TTL 15 menit',
                color: AmanahColors.blue,
              ),
              StatusChip(label: 'Refresh TTL 7 hari', color: AmanahColors.blue),
              StatusChip(label: 'Nilai sintetis', color: AmanahColors.amber),
            ],
          ),
        ],
      ),
    );
  }
}

class _ScreenGuardCard extends StatelessWidget {
  const _ScreenGuardCard({required this.screenGuard, required this.active});

  final ScreenGuard screenGuard;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final supported = screenGuard.isSupported;
    final tone = active
        ? AmanahColors.mint
        : supported
        ? AmanahColors.blue
        : AmanahColors.amber;
    final status = active
        ? 'AKTIF'
        : supported
        ? 'SIAP'
        : 'TIDAK DI WEB';
    final detail = active
        ? 'FLAG_SECURE aktif selama tab Sesi terbuka di Android.'
        : supported
        ? 'FLAG_SECURE dipasang saat tab Sesi dibuka di Android.'
        : 'FLAG_SECURE hanya tersedia di Android. Demo web tidak mengklaim proteksi tangkapan layar.';
    return SurfaceCard(
      color: AmanahColors.inkSoft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.visibility_off_rounded, color: tone, size: 21),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Proteksi layar - ${screenGuard.label}',
                        style: const TextStyle(
                          fontSize: 12.3,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    StatusChip(label: status, color: tone),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  detail,
                  style: const TextStyle(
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
    );
  }
}

class _AuditCard extends StatelessWidget {
  const _AuditCard({required this.controller});

  final SessionController controller;

  @override
  Widget build(BuildContext context) {
    final entries = controller.audit;
    if (entries.isEmpty) {
      return const SurfaceCard(
        child: Text(
          'Belum ada aktivitas sesi.',
          style: TextStyle(color: AmanahColors.muted, fontSize: 11.5),
        ),
      );
    }
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(
        children: [
          for (final entry in entries.take(6))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(top: 4),
                    decoration: BoxDecoration(
                      color: _toneColor(entry.tone),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Text(
                    entry.timeLabel,
                    style: const TextStyle(
                      color: AmanahColors.muted,
                      fontSize: 10.5,
                      fontFamily: 'monospace',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      entry.message,
                      style: const TextStyle(
                        color: AmanahColors.text,
                        fontSize: 11.2,
                        height: 1.35,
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

  Color _toneColor(AuditTone tone) {
    return switch (tone) {
      AuditTone.info => AmanahColors.blue,
      AuditTone.success => AmanahColors.mint,
      AuditTone.warning => AmanahColors.amber,
      AuditTone.danger => AmanahColors.danger,
    };
  }
}

class _PrinciplesCard extends StatelessWidget {
  const _PrinciplesCard();

  @override
  Widget build(BuildContext context) {
    return const SurfaceCard(
      child: Column(
        children: [
          BulletRow(
            'Penyimpanan memakai flutter_secure_storage; tidak ada fallback ke SharedPreferences.',
          ),
          BulletRow(
            'Access token berumur pendek (15 menit) dan refresh token dibatasi 7 hari di demo ini.',
          ),
          BulletRow(
            'Rotasi mengganti kedua token; logout menghapus semua kunci vault lokal.',
          ),
          BulletRow('Pesan error dan log tidak pernah memuat nilai token.'),
        ],
      ),
    );
  }
}
