// TEST aturan TTL cache posts (Minggu 11).
//
// Memastikan tab Posts tidak memanggil jaringan berulang saat cache masih
// segar, dan tetap refresh saat cache basi/kosong.

import 'package:flutter_test/flutter_test.dart';
import 'package:week11_performance/features/posts/domain/cache_freshness.dart';

void main() {
  final now = DateTime(2026, 11, 20, 10, 0);

  test('cache tanpa timestamp dianggap basi', () {
    expect(isCacheFresh(null, now: now), isFalse);
  });

  test('cache berumur 1 menit masih segar', () {
    expect(
      isCacheFresh(now.subtract(const Duration(minutes: 1)), now: now),
      isTrue,
    );
  });

  test('cache berumur 6 menit dianggap basi', () {
    expect(
      isCacheFresh(now.subtract(const Duration(minutes: 6)), now: now),
      isFalse,
    );
  });

  test('timestamp tepat di batas TTL dianggap basi', () {
    expect(isCacheFresh(now.subtract(postCacheTtl), now: now), isFalse);
  });

  test('timestamp masa depan dianggap basi (jam mundur)', () {
    expect(
      isCacheFresh(now.add(const Duration(minutes: 2)), now: now),
      isFalse,
    );
  });

  test('TTL dapat diubah untuk pengujian', () {
    final cachedAt = now.subtract(const Duration(minutes: 2));
    expect(
      isCacheFresh(cachedAt, now: now, ttl: const Duration(minutes: 1)),
      isFalse,
    );
  });
}
