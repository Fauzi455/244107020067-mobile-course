/// Aturan pemeriksaan rahasia yang dipakai aplikasi dan `tool/check_secrets.dart`.
///
/// Pemeriksaan ini bukan pengganti GitHub secret scanning. Tujuannya menangkap
/// kesalahan yang paling sering terjadi sebelum commit: keystore ikut dilacak,
/// file `.env` masuk repository, atau token tertulis langsung di source.
class SecretFinding {
  const SecretFinding({required this.path, required this.reason});

  final String path;
  final String reason;

  @override
  String toString() => '$path: $reason';
}

class SecretGuard {
  SecretGuard._();

  /// Nama berkas yang tidak boleh ikut dilacak repository.
  static const Set<String> forbiddenFileNames = {
    'key.properties',
    '.env',
    'google-services.json',
    'id_rsa',
    'id_ed25519',
  };

  /// Ekstensi material signing atau kunci privat.
  static const Set<String> forbiddenExtensions = {
    '.jks',
    '.keystore',
    '.p12',
    '.pem',
    '.key',
  };

  // Pola dipecah menjadi potongan string agar berkas pemeriksa ini sendiri
  // tidak terdeteksi sebagai secret saat dipindai.
  static final List<MapEntry<RegExp, String>> _contentRules = [
    MapEntry(
      RegExp(
        '-----BEGIN '
        r'(?:[A-Z ]+ )?PRIVATE KEY-----',
      ),
      'Private key tertanam di source',
    ),
    MapEntry(
      RegExp(
        'AI'
        'za[0-9A-Za-z_-]{35}',
      ),
      'Kemungkinan Google API key',
    ),
    MapEntry(
      RegExp(
        'gh'
        r'[pousr]_[A-Za-z0-9]{36,}',
      ),
      'Kemungkinan GitHub token',
    ),
    MapEntry(
      RegExp(
        'AK'
        'IA[0-9A-Z]{16}',
      ),
      'Kemungkinan AWS access key',
    ),
    MapEntry(
      RegExp(
        r'''\b(?:password|secret|token)\b\s*[:=]\s*['"][^'"]{8,}['"]''',
        caseSensitive: false,
      ),
      'Kredensial hardcoded',
    ),
  ];

  static String _baseName(String path) {
    final normalized = path.replaceAll('\\', '/');
    final index = normalized.lastIndexOf('/');
    return (index == -1 ? normalized : normalized.substring(index + 1))
        .toLowerCase();
  }

  static bool isForbiddenPath(String path) {
    final name = _baseName(path);
    if (forbiddenFileNames.contains(name)) return true;
    return forbiddenExtensions.any(name.endsWith);
  }

  static List<SecretFinding> scanPath(String path) {
    if (!isForbiddenPath(path)) return const [];
    return [
      SecretFinding(path: path, reason: 'Nama atau ekstensi berkas sensitif'),
    ];
  }

  static List<SecretFinding> scanText(String path, String content) {
    final findings = <SecretFinding>[];
    for (final rule in _contentRules) {
      if (rule.key.hasMatch(content)) {
        findings.add(SecretFinding(path: path, reason: rule.value));
      }
    }
    return findings;
  }

  static List<SecretFinding> scanFile(String path, String? content) {
    final findings = <SecretFinding>[...scanPath(path)];
    if (content != null) {
      findings.addAll(scanText(path, content));
    }
    return findings;
  }
}
