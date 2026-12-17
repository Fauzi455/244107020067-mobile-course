// KUOTA sesi (Minggu 10) - mitigasi biaya AI API.
//
// Kuota disimpan di memori (per sesi aplikasi), bukan di server. Untuk produk
// nyata, kuota per pengguna harus ditegakkan di backend agar tidak bisa
// dilewati dengan menghapus data aplikasi.

class AssistantQuota {
  AssistantQuota({this.maxRequests = 20}) : assert(maxRequests > 0);

  final int maxRequests;
  int _used = 0;

  int get used => _used;
  int get remaining => maxRequests - _used;
  bool get exhausted => _used >= maxRequests;

  /// Mengembalikan `true` bila permintaan boleh dilanjutkan.
  bool consume() {
    if (exhausted) return false;
    _used++;
    return true;
  }

  void reset() => _used = 0;
}
