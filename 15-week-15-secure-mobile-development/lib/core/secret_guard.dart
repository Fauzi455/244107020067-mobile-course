import 'dart:io';

class SecretFinding {
  const SecretFinding({
    required this.path,
    required this.line,
    required this.rule,
    required this.preview,
  });

  final String path;
  final int line;
  final String rule;
  final String preview;

  @override
  String toString() => '$path:$line [$rule] $preview';
}

class SecretScanReport {
  const SecretScanReport({
    required this.findings,
    required this.forbiddenFiles,
    required this.filesScanned,
    required this.textFiles,
    required this.binaryFiles,
  });

  final List<SecretFinding> findings;
  final List<String> forbiddenFiles;
  final int filesScanned;
  final int textFiles;
  final int binaryFiles;

  bool get clean => findings.isEmpty && forbiddenFiles.isEmpty;
}

class _SecretRule {
  const _SecretRule(this.label, this.pattern);

  final String label;
  final RegExp pattern;
}

/// Pemindai rahasia sederhana untuk higiene repositori.
///
/// Nilai sintetis yang diberi penanda `DEMO_`/`SINTETIS` atau memakai domain
/// `example.test` diizinkan agar contoh demo tidak dianggap rahasia nyata.
class SecretGuard {
  static const Set<String> skippedDirectories = <String>{
    '.dart_tool',
    '.git',
    '.idea',
    'build',
    'coverage',
    'node_modules',
    'screenshots',
  };

  static const Set<String> binaryExtensions = <String>{
    '.png',
    '.jpg',
    '.jpeg',
    '.gif',
    '.ico',
    '.webp',
    '.so',
    '.aab',
    '.apk',
    '.jar',
    '.zip',
    '.ttf',
    '.otf',
    '.woff',
    '.woff2',
    '.dex',
    '.class',
  };

  static const Map<String, String> forbiddenFileNames = <String, String>{
    'key.properties': 'Konfigurasi signing lokal',
    'google-services.json': 'Konfigurasi Firebase',
    'googleservice-info.plist': 'Konfigurasi Firebase iOS',
    'firebase_options.dart': 'Konfigurasi Firebase yang dihasilkan',
    '.env': 'Berkas environment lokal',
  };

  static const Set<String> forbiddenExtensions = <String>{
    '.jks',
    '.keystore',
    '.p12',
  };

  static final List<_SecretRule> _rules = <_SecretRule>[
    _SecretRule('Google API key', RegExp(r'AIza[0-9A-Za-z_-]{35}')),
    _SecretRule('GitHub token', RegExp(r'\bgh[pousr]_[A-Za-z0-9]{30,}\b')),
    _SecretRule('AWS access key', RegExp(r'\bAKIA[0-9A-Z]{16}\b')),
    _SecretRule(
      'Private key block',
      RegExp(r'-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----'),
    ),
    _SecretRule(
      'JWT',
      RegExp(
        r'\beyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\b',
      ),
    ),
    _SecretRule(
      'Assignment rahasia',
      RegExp(
        r'''(?:api[_-]?key|client_secret|password|passwd|secret|access_token|refresh_token)\s*[:=]\s*["']([A-Za-z0-9+/=_-]{16,})["']''',
        caseSensitive: false,
      ),
    ),
  ];

  SecretScanReport scan(Directory root) {
    final findings = <SecretFinding>[];
    final forbidden = <String>[];
    var filesScanned = 0;
    var textFiles = 0;
    var binaryFiles = 0;
    final rootPath = root.absolute.path.endsWith(Platform.pathSeparator)
        ? root.absolute.path
        : '${root.absolute.path}${Platform.pathSeparator}';

    for (final entity in root.listSync(recursive: true, followLinks: false)) {
      if (entity is! File) {
        continue;
      }
      final relative = entity.path
          .substring(rootPath.length)
          .replaceAll('\\', '/');
      final segments = relative.split('/');
      if (segments.take(segments.length - 1).any(skippedDirectories.contains)) {
        continue;
      }
      final baseName = segments.last;
      final lowerName = baseName.toLowerCase();
      if (forbiddenFileNames.containsKey(lowerName) ||
          forbiddenExtensions.any(lowerName.endsWith)) {
        forbidden.add(relative);
        findings.add(
          SecretFinding(
            path: relative,
            line: 0,
            rule: 'Nama berkas terlarang',
            preview: forbiddenFileNames[lowerName] ?? 'Ekstensi rahasia',
          ),
        );
        continue;
      }
      filesScanned++;
      final extension = _extension(lowerName);
      if (binaryExtensions.contains(extension)) {
        binaryFiles++;
        continue;
      }
      String content;
      try {
        content = entity.readAsStringSync();
      } on FileSystemException {
        binaryFiles++;
        continue;
      } on FormatException {
        binaryFiles++;
        continue;
      }
      textFiles++;
      final lines = content.split('\n');
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        for (final rule in _rules) {
          final matches = rule.pattern.allMatches(line);
          for (final match in matches) {
            final matched = match.group(0) ?? '';
            if (_isSynthetic(line, matched)) {
              continue;
            }
            findings.add(
              SecretFinding(
                path: relative,
                line: i + 1,
                rule: rule.label,
                preview: _mask(matched),
              ),
            );
          }
        }
      }
    }
    return SecretScanReport(
      findings: findings,
      forbiddenFiles: forbidden,
      filesScanned: filesScanned,
      textFiles: textFiles,
      binaryFiles: binaryFiles,
    );
  }

  static String _extension(String lowerName) {
    final index = lowerName.lastIndexOf('.');
    if (index <= 0) {
      return '';
    }
    return lowerName.substring(index);
  }

  static bool _isSynthetic(String line, String matched) {
    final lowerLine = line.toLowerCase();
    final lowerMatch = matched.toLowerCase();
    return lowerLine.contains('sintetis') ||
        lowerLine.contains('contoh') ||
        lowerMatch.contains('demo_') ||
        lowerMatch.contains('demo-') ||
        lowerMatch.contains('example.test') ||
        lowerMatch.contains('[redacted]') ||
        lowerMatch.contains('your_') ||
        lowerLine.contains('contoh rahasia');
  }

  static String _mask(String value) {
    if (value.length <= 6) {
      return '***';
    }
    return '${value.substring(0, 3)}***${value.substring(value.length - 2)}';
  }
}
