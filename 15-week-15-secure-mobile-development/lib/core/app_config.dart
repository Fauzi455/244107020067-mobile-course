/// Konfigurasi aplikasi yang dibaca saat build lewat `--dart-define`.
///
/// Kelas ini hanya menyimpan konfigurasi non-rahasia. Nilai seperti API key,
/// password, atau private key tidak boleh dimasukkan ke sini karena
/// `--dart-define` ikut terkompilasi ke dalam artefak.
class AppConfig {
  const AppConfig({required this.apiBaseUrl, required this.environment});

  /// Nilai bawaan sengaja memakai domain contoh `.test` yang bukan milik siapa pun.
  factory AppConfig.fromEnvironment() {
    return AppConfig.validate(
      apiBaseUrl: const String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'https://api.example.test',
      ),
      environment: const String.fromEnvironment(
        'APP_ENV',
        defaultValue: 'demo',
      ),
    );
  }

  static AppConfig validate({
    required String apiBaseUrl,
    String environment = 'demo',
  }) {
    final raw = apiBaseUrl.trim();
    if (raw.isEmpty || raw.contains(RegExp(r'\s'))) {
      throw const FormatException('URL API kosong atau mengandung spasi.');
    }
    final uri = Uri.tryParse(raw);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      throw const FormatException('URL API tidak lengkap.');
    }
    if (uri.scheme != 'https') {
      throw const FormatException('URL API wajib memakai HTTPS.');
    }
    if (uri.userInfo.isNotEmpty) {
      throw const FormatException(
        'URL API tidak boleh memuat kredensial (user:password@host).',
      );
    }
    if (uri.hasQuery || uri.hasFragment) {
      throw const FormatException(
        'URL API konfigurasi tidak boleh memuat query atau fragmen.',
      );
    }
    final env = environment.trim();
    if (env.isEmpty) {
      throw const FormatException('Nama environment wajib diisi.');
    }
    return AppConfig(apiBaseUrl: raw, environment: env);
  }

  final String apiBaseUrl;
  final String environment;

  Uri get apiUri => Uri.parse(apiBaseUrl);

  bool get isHttps => apiUri.scheme == 'https';

  String get host => apiUri.host;
}
