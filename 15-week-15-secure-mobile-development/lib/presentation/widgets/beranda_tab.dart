import 'package:material_ui/material_ui.dart';

import '../../core/app_config.dart';
import '../theme/palette.dart';
import 'common.dart';

class BerandaTab extends StatelessWidget {
  const BerandaTab({
    super.key,
    required this.config,
    required this.deviceSecureStorage,
  });

  final AppConfig config;
  final bool deviceSecureStorage;

  static const List<_OwaspItem> _owasp = <_OwaspItem>[
    _OwaspItem(
      'M1',
      'Improper Credential Usage',
      'Vault aman + redaksi',
      'Aktif',
      AmanahColors.mint,
    ),
    _OwaspItem(
      'M2',
      'Inadequate Supply Chain',
      'Lockfile, pub outdated',
      'Terpantau',
      AmanahColors.blue,
    ),
    _OwaspItem(
      'M3',
      'Insecure Auth/Authorization',
      'Otorisasi tetap di server',
      'Server',
      AmanahColors.amber,
    ),
    _OwaspItem(
      'M4',
      'Input/Output Validation',
      'Validasi server di luar demo',
      'Sebagian',
      AmanahColors.amber,
    ),
    _OwaspItem(
      'M5',
      'Insecure Communication',
      'HTTPS + network config',
      'Aktif',
      AmanahColors.mint,
    ),
    _OwaspItem(
      'M6',
      'Inadequate Privacy Controls',
      'Data minimization',
      'Aktif',
      AmanahColors.mint,
    ),
    _OwaspItem(
      'M7',
      'Insufficient Binary Protections',
      'Obfuscate + split symbols',
      'Aktif',
      AmanahColors.mint,
    ),
    _OwaspItem(
      'M8',
      'Security Misconfiguration',
      'Manifest ketat + FLAG_SECURE',
      'Aktif',
      AmanahColors.mint,
    ),
    _OwaspItem(
      'M9',
      'Insecure Data Storage',
      'Tanpa SharedPreferences',
      'Aktif',
      AmanahColors.mint,
    ),
    _OwaspItem(
      'M10',
      'Insufficient Cryptography',
      'Keystore / Keychain',
      'Aktif',
      AmanahColors.mint,
    ),
  ];

  static const List<_RiskItem> _risks = <_RiskItem>[
    _RiskItem(
      'R1',
      'Verifikasi perangkat belum dilakukan',
      'Tidak ada perangkat atau emulator di lingkungan ini; bukti dinamis run-as belum dapat diambil.',
    ),
    _RiskItem(
      'R2',
      'Tanpa certificate pinning',
      'Domain api.example.test bukan milik pengembang dan belum ada rencana rotasi pin.',
    ),
    _RiskItem(
      'R3',
      'Otorisasi ada di server',
      'Demo tidak menyertakan backend; guard di klien hanya untuk pengalaman pengguna.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        key: const PageStorageKey<String>('beranda-scroll'),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _HeroCard(config: config),
            const SizedBox(height: 12),
            _ModeBanner(deviceSecureStorage: deviceSecureStorage),
            const SizedBox(height: 12),
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.query_stats_rounded,
                        size: 18,
                        color: AmanahColors.mint,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Ringkasan kontrol lokal',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.55,
                    children: const [
                      MetricTile(
                        icon: Icons.lock_rounded,
                        label: 'Penyimpanan sesi',
                        value: 'Secure vault',
                        color: AmanahColors.mint,
                      ),
                      MetricTile(
                        icon: Icons.visibility_off_rounded,
                        label: 'Pola redaksi log',
                        value: '9 pola aktif',
                        color: AmanahColors.blue,
                      ),
                      MetricTile(
                        icon: Icons.wifi_tethering_rounded,
                        label: 'Transport API',
                        value: 'HTTPS wajib',
                        color: AmanahColors.amber,
                      ),
                      MetricTile(
                        icon: Icons.cloud_off_rounded,
                        label: 'Backup & transfer',
                        value: 'Nonaktif',
                        color: AmanahColors.mint,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SectionHeading(
              'Kontrol OWASP Mobile Top 10',
              trailing: 'Edisi 2024',
            ),
            SurfaceCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _owasp.length,
                separatorBuilder: (_, _) =>
                    const Divider(height: 1, color: AmanahColors.border),
                itemBuilder: (context, index) {
                  final item = _owasp[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 34,
                          height: 30,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: item.color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: item.color.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Text(
                            item.code,
                            style: TextStyle(
                              color: item.color,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                item.note,
                                style: const TextStyle(
                                  color: AmanahColors.muted,
                                  fontSize: 10.2,
                                  height: 1.25,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        StatusChip(label: item.status, color: item.color),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SectionHeading('Risiko yang diterima', trailing: 'R1 - R3'),
            SurfaceCard(
              child: Column(
                children: [
                  for (var i = 0; i < _risks.length; i++) ...[
                    if (i > 0)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Divider(height: 1, color: AmanahColors.border),
                      ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StatusChip(
                          label: _risks[i].code,
                          color: AmanahColors.amber,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _risks[i].title,
                                style: const TextStyle(
                                  fontSize: 12.2,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _risks[i].detail,
                                style: const TextStyle(
                                  color: AmanahColors.muted,
                                  fontSize: 11,
                                  height: 1.38,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SectionHeading('Batas bukti'),
            const SurfaceCard(
              color: AmanahColors.inkSoft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BulletRow(
                    'Semua angka, hash, dan keluaran perintah berasal dari docs/verification/.',
                  ),
                  BulletRow(
                    'Tidak ada klaim dashboard, server, atau pengujian perangkat yang belum dijalankan.',
                    icon: Icons.info_outline_rounded,
                    color: AmanahColors.amber,
                  ),
                  BulletRow(
                    'Demo web memakai vault memori sesi; build Android memakai flutter_secure_storage.',
                    icon: Icons.language_rounded,
                    color: AmanahColors.blue,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.config});

  final AppConfig config;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AmanahColors.mint.withValues(alpha: 0.35)),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0E4B3F), Color(0xFF102C46), Color(0xFF0F2439)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AmanahColors.mint.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AmanahColors.mint.withValues(alpha: 0.45),
                  ),
                ),
                child: const Icon(
                  Icons.shield_rounded,
                  color: AmanahColors.mint,
                  size: 28,
                ),
              ),
              const SizedBox(width: 13),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AMANAH',
                      style: TextStyle(
                        color: AmanahColors.mint,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2.2,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Vault pribadi mahasiswa',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.4,
                        height: 1.15,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Keamanan diperlakukan sebagai properti sistem: disimpan aman, diredaksi sebelum terlihat, dan diverifikasi dengan bukti.',
            style: TextStyle(
              color: AmanahColors.muted,
              fontSize: 11.5,
              height: 1.42,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              const StatusChip(
                label: 'v1.0.0+1',
                color: AmanahColors.blue,
                icon: Icons.sell_outlined,
              ),
              const StatusChip(
                label: '7 kontrol aktif',
                color: AmanahColors.mint,
                icon: Icons.verified_user_outlined,
              ),
              StatusChip(
                label: config.environment.toUpperCase(),
                color: AmanahColors.amber,
                icon: Icons.tune_rounded,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ModeBanner extends StatelessWidget {
  const _ModeBanner({required this.deviceSecureStorage});

  final bool deviceSecureStorage;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      color: AmanahColors.panelAlt.withValues(alpha: 0.65),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AmanahColors.blue.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              deviceSecureStorage
                  ? Icons.phone_android_rounded
                  : Icons.science_outlined,
              color: AmanahColors.blue,
              size: 20,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  deviceSecureStorage
                      ? 'Mode perangkat aman'
                      : 'Mode demo web yang jujur',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  deviceSecureStorage
                      ? 'Token demo disimpan lewat flutter_secure_storage (Keystore/Keychain) dan layar Sesi diproteksi FLAG_SECURE.'
                      : 'Di web, token sintetis hanya hidup di memori sesi dan hilang saat halaman ditutup. Build Android memakai Keystore lewat flutter_secure_storage.',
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

class _OwaspItem {
  const _OwaspItem(this.code, this.title, this.note, this.status, this.color);

  final String code;
  final String title;
  final String note;
  final String status;
  final Color color;
}

class _RiskItem {
  const _RiskItem(this.code, this.title, this.detail);

  final String code;
  final String title;
  final String detail;
}
