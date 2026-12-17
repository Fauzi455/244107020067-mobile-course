// ATURAN kesegaran cache posts (domain, Minggu 11).
//
// Dipisahkan dari notifier agar bisa diuji tanpa widget/provider. Tujuannya
// mencegah request API berulang saat data cache masih baru: buka tab Posts
// berkali-kali dalam 5 menit tidak memicu jaringan lagi.

/// Umur maksimum cache sebelum dianggap basi.
const Duration postCacheTtl = Duration(minutes: 5);

/// True bila `cachedAt` ada dan umurnya masih di bawah TTL.
///
/// Timestamp di masa depan (mis. jam perangkat mundur) dianggap tidak segar
/// supaya data tetap dimuat ulang.
bool isCacheFresh(
  DateTime? cachedAt, {
  DateTime? now,
  Duration ttl = postCacheTtl,
}) {
  if (cachedAt == null) return false;
  final age = (now ?? DateTime.now()).difference(cachedAt);
  return !age.isNegative && age < ttl;
}
