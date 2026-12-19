/// Data kandidat rilis dan preflight yang ditampilkan di aplikasi.
class PreflightItem {
  const PreflightItem({
    required this.id,
    required this.label,
    required this.command,
    required this.result,
  });

  final String id;
  final String label;
  final String command;
  final String result;
}

const betaTag = 'v1.2.0-beta.1';

const releaseChanges = <String>[
  'Papan kandidat beta dengan checklist preflight lokal.',
  'Perekam event beta_feedback_sent tanpa data pribadi.',
  'Mode log lokal otomatis saat Firebase belum terkonfigurasi.',
  'Kebijakan triage untuk menahan perluasan sebelum bukti lengkap.',
];

const preflightItems = <PreflightItem>[
  PreflightItem(
    id: 'format',
    label: 'Format Dart',
    command: 'dart format --output=none --set-exit-if-changed .',
    result: '0 berkas berubah',
  ),
  PreflightItem(
    id: 'analyze',
    label: 'Analisis statis',
    command: 'flutter analyze --fatal-infos',
    result: 'No issues found',
  ),
  PreflightItem(
    id: 'test',
    label: 'Unit & widget test',
    command: 'flutter test --reporter expanded',
    result: 'Semua test lulus',
  ),
  PreflightItem(
    id: 'aab',
    label: 'Build AAB release',
    command: 'flutter build appbundle --release',
    result: 'app-release.aab terbentuk',
  ),
  PreflightItem(
    id: 'apk',
    label: 'Build APK release',
    command: 'flutter build apk --release',
    result: 'app-release.apk terbentuk',
  ),
];

const nextReleaseSteps = <String>[
  'Hubungkan project Firebase dengan flutterfire configure, lalu verifikasi '
      'beta_feedback_sent dan error non-fatal di dashboard.',
  'Siapkan keystore produksi lewat GitHub Actions Secrets, bukan di repo.',
  'Undang tester internal, catat perangkat dan temuannya di release report.',
];

/// Log contoh yang sudah disamarkan untuk ilustrasi analisis AI.
const sampleSanitizedLog = <String>[
  'beta_feedback_sent',
  '  screen_name=beta_feedback_page',
  '  app=1.2.0+5',
  'BetaProbeException: Uji error non-fatal Week 14',
  '  app=1.2.0+5',
  '  email=[EMAIL]',
  '  authorization=[REDACTED]',
  '  installation_id=[REDACTED]',
];
