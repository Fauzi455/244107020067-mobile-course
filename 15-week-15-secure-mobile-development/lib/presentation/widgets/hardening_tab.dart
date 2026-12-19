import 'package:material_ui/material_ui.dart';

import '../../core/app_config.dart';
import '../theme/palette.dart';
import 'common.dart';

class HardeningTab extends StatelessWidget {
  const HardeningTab({super.key, required this.config});

  final AppConfig config;

  static const List<_ControlItem> _controls = <_ControlItem>[
    _ControlItem(
      'Secure storage',
      'FlutterSecureStorage v11 dengan namespace amanah_vault; tanpa SharedPreferences.',
      Icons.lock_rounded,
      AmanahColors.mint,
      'TERPASANG',
    ),
    _ControlItem(
      'Redaksi log',
      'LogRedactor menyamarkan 9 pola; log sistem hanya aktif saat kDebugMode.',
      Icons.visibility_off_rounded,
      AmanahColors.blue,
      'TERPASANG',
    ),
    _ControlItem(
      'Manifest & backup',
      'allowBackup=false, fullBackupContent=false, dataExtractionRules untuk Android 12+.',
      Icons.cloud_off_rounded,
      AmanahColors.mint,
      'TERPASANG',
    ),
    _ControlItem(
      'Jaringan',
      'usesCleartextTraffic=false dan network_security_config dengan CA sistem saja.',
      Icons.wifi_tethering_rounded,
      AmanahColors.mint,
      'TERPASANG',
    ),
    _ControlItem(
      'Rahasia & config',
      'AppConfig membaca --dart-define; pemindai rahasia 0 temuan; .gitignore menutup keystore.',
      Icons.key_off_rounded,
      AmanahColors.amber,
      'TERPASANG',
    ),
    _ControlItem(
      'FLAG_SECURE',
      'MethodChannel id.polinema.jti.amanah/security di MainActivity.kt untuk tab Sesi.',
      Icons.shield_rounded,
      AmanahColors.blue,
      'TERPASANG',
    ),
    _ControlItem(
      'Build release',
      'APK dibangun dengan --obfuscate --split-debug-info=build/symbols.',
      Icons.memory_rounded,
      AmanahColors.mint,
      'TERPASANG',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        key: const PageStorageKey<String>('hardening-scroll'),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const TabHeader(
              eyebrow: 'PRAKTIKUM 4 - HARDENING',
              title: 'Hardening rilis',
              subtitle: 'Kontrol yang tertanam di kode, manifest, dan perintah build. Bukti lengkap ada di docs/.',
            ),
            SurfaceCard(
              color: AmanahColors.panelAlt.withValues(alpha: 0.7),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: AmanahColors.mint.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.verified_user_rounded,
                      color: AmanahColors.mint,
                      size: 25,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '7 kontrol terpasang',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Diverifikasi lewat unit/widget test, analisis APK, dan pemeriksaan statis.',
                          style: TextStyle(
                            color: AmanahColors.muted,
                            fontSize: 10.8,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SectionHeading('Daftar kontrol', trailing: 'STATIS'),
            for (final item in _controls) ...[
              _ControlTile(item: item),
              const SizedBox(height: 9),
            ],
            const SectionHeading('Konfigurasi build'),
            SurfaceCard(
              child: Column(
                children: [
                  InfoRow(
                    label: 'API_BASE_URL',
                    value: config.apiBaseUrl,
                    mono: true,
                    valueColor: AmanahColors.mint,
                  ),
                  const Divider(height: 14, color: AmanahColors.border),
                  InfoRow(label: 'APP_ENV', value: config.environment),
                  const Divider(height: 14, color: AmanahColors.border),
                  const InfoRow(
                    label: 'Sifat nilai',
                    value: 'Konfigurasi, bukan rahasia',
                    valueColor: AmanahColors.amber,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const SurfaceCard(
              color: AmanahColors.inkSoft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BulletRow(
                    'Nilai --dart-define ikut terkompilasi dan dapat diekstrak; jangan pernah menyimpan API key di sana.',
                    icon: Icons.warning_amber_rounded,
                    color: AmanahColors.amber,
                  ),
                  BulletRow(
                    'Jika sebuah rahasia sempat ter-commit, anggap bocor lalu rotasi; menghapus commit saja tidak cukup.',
                    icon: Icons.warning_amber_rounded,
                    color: AmanahColors.amber,
                  ),
                ],
              ),
            ),
            const SectionHeading('Perintah verifikasi'),
            const CodePanel(
              label: 'TARGET LOKAL',
              text: 'flutter analyze --fatal-infos\nflutter test --coverage\ndart run tool/check_secrets.dart\nflutter build apk --release --obfuscate --split-debug-info=build/symbols',
              accent: AmanahColors.blue,
            ),
            const SectionHeading('Keterbatasan pengujian'),
            const SurfaceCard(
              color: AmanahColors.inkSoft,
              borderColor: AmanahColors.amber,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BulletRow(
                    'Tidak ada perangkat atau emulator di lingkungan ini, sehingga run-as dan FLAG_SECURE belum diuji dinamis.',
                    icon: Icons.phone_android_rounded,
                    color: AmanahColors.amber,
                  ),
                  BulletRow(
                    'Demo web memakai memori sesi, bukan Keystore; screenshot web tidak membuktikan enkripsi perangkat.',
                    icon: Icons.language_rounded,
                    color: AmanahColors.amber,
                  ),
                  BulletRow(
                    'Tidak ada backend nyata; otorisasi server dan IDOR tidak dapat diuji di sini.',
                    icon: Icons.dns_outlined,
                    color: AmanahColors.amber,
                  ),
                  BulletRow(
                    'Certificate pinning tidak diterapkan karena domain contoh bukan milik pengembang.',
                    icon: Icons.gpp_maybe_outlined,
                    color: AmanahColors.amber,
                  ),
                  BulletRow(
                    'APK release masih ditandatangani debug key lokal; bukan artefak siap unggah ke Play Store.',
                    icon: Icons.approval_outlined,
                    color: AmanahColors.amber,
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

class _ControlTile extends StatelessWidget {
  const _ControlTile({required this.item});

  final _ControlItem item;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.all(13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: item.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(item.icon, size: 19, color: item.color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    StatusChip(label: item.status, color: item.color),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item.detail,
                  style: const TextStyle(
                    color: AmanahColors.muted,
                    fontSize: 10.7,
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

class _ControlItem {
  const _ControlItem(
    this.title,
    this.detail,
    this.icon,
    this.color,
    this.status,
  );

  final String title;
  final String detail;
  final IconData icon;
  final Color color;
  final String status;
}
