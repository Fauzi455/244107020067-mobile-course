/// Temuan pemeriksaan rahasia pada satu berkas.
class SecretIssue {
  const SecretIssue({required this.path, required this.reason});

  final String path;
  final String reason;

  @override
  String toString() => '$path -> $reason';
}

/// Penjaga berkas rilis: memastikan material signing, konfigurasi Firebase,
/// dan kredensial tidak ikut masuk ke repositori kandidat beta.
///
/// Ini bukan pengganti secret scanning milik GitHub. Pemeriksaan lokal ini
/// menangkap kesalahan umum sebelum commit: keystore, `key.properties`,
/// `google-services.json`, `.env`, atau kredensial yang tertulis di source.
class SecretSentinel {
  const SecretSentinel._();

  /// Nama berkas yang tidak boleh ada di repositori kandidat.
  static const blockedNames = <String>{
    'key.properties',
    '.env',
    'google-services.json',
    'googleservice-info.plist',
    'upload-keystore.jks',
    'release-keystore.jks',
  };

  /// Ekstensi material kunci atau signing.
  static const blockedSuffixes = <String>[
    '.jks',
    '.keystore',
    '.p12',
    '.pfx',
    '.pem',
    '.key',
  ];

  /// Pola isi berkas yang dianggap berbahaya bila ikut terkirim.
  /// String dipecah agar berkas ini sendiri tidak memicu temuannya.
  static final List<(RegExp, String)> _contentRules = <(RegExp, String)>[
    (
      RegExp(
        '-----BEGIN '
        '(?:[A-Z ]+ )?PRIVATE KEY-----',
      ),
      'Blok private key ditemukan di dalam berkas',
    ),
    (
      RegExp(
        'AI'
        'za[0-9A-Za-z_\\-]{35}',
      ),
      'Kemungkinan Google/Firebase API key',
    ),
    (
      RegExp(
        'gh'
        '[pousr]_[A-Za-z0-9]{36,}',
      ),
      'Kemungkinan GitHub personal access token',
    ),
    (
      RegExp(
        'AK'
        'IA[0-9A-Z]{16}',
      ),
      'Kemungkinan AWS access key ID',
    ),
    (
      RegExp(
        r'''\b(?:password|passwd|secret|token|api[_-]?key)\b\s*[:=]\s*['"][^'"]{8,}['"]''',
        caseSensitive: false,
      ),
      'Kredensial hardcoded di source',
    ),
  ];

  static String _fileName(String path) {
    final normalized = path.replaceAll('\\', '/');
    final slash = normalized.lastIndexOf('/');
    return (slash < 0 ? normalized : normalized.substring(slash + 1))
        .toLowerCase();
  }

  /// Menilai nama berkas saja (tanpa membaca isinya).
  static bool isBlockedPath(String path) {
    final name = _fileName(path);
    if (blockedNames.contains(name)) return true;
    return blockedSuffixes.any(name.endsWith);
  }

  static List<SecretIssue> inspectPath(String path) {
    if (!isBlockedPath(path)) return const <SecretIssue>[];
    return <SecretIssue>[
      SecretIssue(
        path: path,
        reason: 'Nama atau ekstensi berkas terlarang untuk repositori',
      ),
    ];
  }

  static List<SecretIssue> inspectContent(String path, String content) {
    final issues = <SecretIssue>[];
    for (final (pattern, reason) in _contentRules) {
      if (pattern.hasMatch(content)) {
        issues.add(SecretIssue(path: path, reason: reason));
      }
    }
    return issues;
  }

  static List<SecretIssue> inspectFile(String path, String? content) {
    return <SecretIssue>[
      ...inspectPath(path),
      if (content != null) ...inspectContent(path, content),
    ];
  }
}
