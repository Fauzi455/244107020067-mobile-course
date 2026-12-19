/// Hasil redaksi log beserta jumlah nilai yang disamarkan.
class RedactionResult {
  const RedactionResult({required this.text, required this.count});

  final String text;
  final int count;
}

class _Rule {
  const _Rule(this.label, this.pattern, this.replacement);

  final String label;
  final RegExp pattern;
  final String replacement;
}

/// Menyamarkan data sensitif sebelum log disimpan, ditampilkan, atau dibagikan.
///
/// Aturan ini adalah lapisan pertahanan, bukan izin untuk mencatat rahasia.
/// Aplikasi tetap tidak boleh menulis token atau password ke log.
class LogRedactor {
  LogRedactor._();

  static const List<String> ruleLabels = <String>[
    'Private key',
    'JWT',
    'Bearer / Basic auth',
    'Email',
    'NIK 16 digit',
    'Nomor telepon',
    'ID heksadesimal panjang',
    'Parameter URL bertanda tangan',
    'Assignment token/password',
  ];

  static final List<_Rule> _rules = <_Rule>[
    _Rule(
      'Private key',
      RegExp(
        r'-----BEGIN [A-Z0-9 ]*PRIVATE KEY-----[\s\S]*?-----END [A-Z0-9 ]*PRIVATE KEY-----',
      ),
      '[PRIVATE_KEY]',
    ),
    _Rule(
      'JWT',
      RegExp(r'\beyJ[A-Za-z0-9_-]{6,}\.[A-Za-z0-9_-]{6,}\.[A-Za-z0-9_-]{6,}\b'),
      '[JWT]',
    ),
    _Rule(
      'Bearer',
      RegExp(
        r'\b(authorization\s*:\s*bearer\s+)[^\s,;]+',
        caseSensitive: false,
      ),
      r'$1[BEARER]',
    ),
    _Rule(
      'Basic auth',
      RegExp(
        r'\b(authorization\s*:\s*basic\s+)[A-Za-z0-9+/=_-]+',
        caseSensitive: false,
      ),
      r'$1[BASIC]',
    ),
    _Rule(
      'Email',
      RegExp(r'[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}'),
      '[EMAIL]',
    ),
    _Rule('NIK', RegExp(r'\b\d{16}\b'), '[NIK]'),
    _Rule('Phone', RegExp(r'(?:\+62|62|0)8[0-9-]{7,13}(?![0-9])'), '[PHONE]'),
    _Rule('Hex ID', RegExp(r'\b[a-fA-F0-9]{32,}\b'), '[HEX_ID]'),
    _Rule(
      'Signed URL',
      RegExp(
        r'([?&](?:sig|signature|token|key|expires)=)[^&\s]+',
        caseSensitive: false,
      ),
      r'$1[REDACTED]',
    ),
    _Rule(
      'Assignment',
      RegExp(
        r'''(["']?(?:api[_-]?key|client_secret|password|passwd|secret|access_token|refresh_token|token)["']?\s*[:=]\s*)("?)([^"'\s,;&}]+)("?)''',
        caseSensitive: false,
      ),
      r'$1$2[REDACTED]$4',
    ),
  ];

  /// Menyamarkan [input] dan mengembalikan teks bersih.
  static String redact(String input) => redactWithCount(input).text;

  /// Menyamarkan [input] sekaligus menghitung jumlah penggantian.
  static RedactionResult redactWithCount(String input) {
    var output = input;
    var count = 0;
    for (final rule in _rules) {
      output = output.replaceAllMapped(rule.pattern, (Match match) {
        final matched = match.group(0) ?? '';
        if (matched.contains('[REDACTED]') ||
            matched.contains('[BEARER]') ||
            matched.contains('[BASIC]') ||
            matched.contains('[JWT]') ||
            matched.contains('[EMAIL]') ||
            matched.contains('[NIK]') ||
            matched.contains('[PHONE]') ||
            matched.contains('[HEX_ID]') ||
            matched.contains('[PRIVATE_KEY]')) {
          return matched;
        }
        count++;
        return _expand(rule.replacement, match);
      });
    }
    return RedactionResult(text: output, count: count);
  }

  /// Mengganti referensi grup `$1`, `$2`, ... dengan hasil tangkapan [match].
  static String _expand(String template, Match match) {
    return template.replaceAllMapped(RegExp(r'\$(\d+)'), (Match ref) {
      final index = int.parse(ref.group(1)!);
      return match.group(index) ?? '';
    });
  }
}
