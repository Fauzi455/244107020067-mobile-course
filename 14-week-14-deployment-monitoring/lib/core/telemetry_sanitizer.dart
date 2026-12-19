/// Aturan minimalisasi data untuk event dan log beta.
class TelemetrySanitizer {
  const TelemetrySanitizer._();

  static const forbiddenKeyParts = <String>[
    'email',
    'token',
    'password',
    'passwd',
    'secret',
    'authorization',
    'api_key',
    'apikey',
    'credential',
    'nik',
    'phone',
    'whatsapp',
    'catatan',
    'note',
    'cookie',
    'user_id',
    'session_id',
  ];

  static final RegExp _emailPattern = RegExp(
    r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}',
  );

  static final RegExp _secretValuePattern = RegExp(
    r'(?:ghp_|gho_|AIza|sk_live_|Bearer\s|eyJ[a-zA-Z0-9_-]{8,})',
  );

  static bool isForbiddenKey(String key) {
    final lower = key.toLowerCase();
    return forbiddenKeyParts.any(lower.contains);
  }

  /// Membuang parameter dengan nama sensitif atau nilai yang mengandung PII /
  /// token. Hanya nilai primitif aman yang dikembalikan.
  static Map<String, Object> sanitizeParameters(Map<String, Object?> raw) {
    final safe = <String, Object>{};
    for (final entry in raw.entries) {
      if (isForbiddenKey(entry.key)) continue;
      final value = entry.value;
      if (value is String) {
        if (_emailPattern.hasMatch(value) ||
            _secretValuePattern.hasMatch(value)) {
          continue;
        }
        safe[entry.key] = value;
      } else if (value is num) {
        safe[entry.key] = value;
      } else if (value is bool) {
        safe[entry.key] = value;
      }
    }
    return safe;
  }

  /// Menyamarkan log mentah sebelum ditempel ke prompt AI atau dokumen.
  static String redactForAi(String rawLog) {
    var text = rawLog;
    text = text.replaceAllMapped(
      RegExp(
        r'Authorization\s*[:=]\s*(?:Bearer\s+)?[A-Za-z0-9._\-]+',
        caseSensitive: false,
      ),
      (match) => 'Authorization=[REDACTED]',
    );
    text = text.replaceAll(
      RegExp(r'Bearer\s+[A-Za-z0-9._\-]+'),
      'Bearer [TOKEN]',
    );
    text = text.replaceAll(_emailPattern, '[EMAIL]');
    text = text.replaceAllMapped(
      RegExp(
        r'''(?:["']?)(password|passwd|token|secret|api[_-]?key|installation_id|session_id|user_id|device_id)(?:["']?)\s*[:=]\s*(?:"[^"]*"|[^\s,;]+)''',
        caseSensitive: false,
      ),
      (match) => '${match.group(1)}=[REDACTED]',
    );
    text = text.replaceAll(
      RegExp(r'\b(?:ghp|gho|AIza)[A-Za-z0-9_\-]{8,}\b'),
      '[TOKEN]',
    );
    text = text.replaceAll(RegExp(r'\b[a-fA-F0-9]{32,}\b'), '[HEX_ID]');
    return text;
  }
}
