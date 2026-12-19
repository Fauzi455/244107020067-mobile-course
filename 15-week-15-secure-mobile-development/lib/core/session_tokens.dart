/// Token sesi sintetis untuk demo/lifecycle. Tidak pernah berisi kredensial nyata.
class SessionTokens {
  const SessionTokens({
    required this.accessToken,
    required this.refreshToken,
    required this.issuedAt,
    this.accessTtl = const Duration(minutes: 15),
    this.refreshTtl = const Duration(days: 7),
  });

  final String accessToken;
  final String refreshToken;
  final DateTime issuedAt;
  final Duration accessTtl;
  final Duration refreshTtl;

  DateTime get accessExpiresAt => issuedAt.add(accessTtl);

  DateTime get refreshExpiresAt => issuedAt.add(refreshTtl);

  bool accessExpiredAt(DateTime now) => !now.isBefore(accessExpiresAt);

  String get maskedAccess => maskToken(accessToken);

  String get maskedRefresh => maskToken(refreshToken);

  /// Menampilkan hanya empat karakter terakhir; token utuh tidak pernah ke UI.
  static String maskToken(String value) {
    if (value.isEmpty) {
      return 'tidak ada';
    }
    if (value.length <= 4) {
      return '****';
    }
    return '•••• ${value.substring(value.length - 4)}';
  }
}
