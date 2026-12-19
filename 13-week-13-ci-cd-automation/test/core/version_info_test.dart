import 'package:flutter_test/flutter_test.dart';
import 'package:week13_cicd/core/version_info.dart';

void main() {
  group('VersionInfo.parse', () {
    test('membaca 1.1.0+2 menjadi komponen versi', () {
      final version = VersionInfo.parse('1.1.0+2');

      expect(version.major, 1);
      expect(version.minor, 1);
      expect(version.patch, 0);
      expect(version.build, 2);
      expect(version.versionName, '1.1.0');
      expect(version.tag, 'v1.1.0');
      expect(version.label, '1.1.0+2');
    });

    test('mengabaikan spasi di awal dan akhir', () {
      expect(VersionInfo.parse('  1.1.0+2  '), currentRelease);
    });

    test('menolak versi tanpa build number', () {
      expect(() => VersionInfo.parse('1.1.0'), throwsFormatException);
    });

    test('menolak komponen yang bukan angka', () {
      expect(() => VersionInfo.parse('1.1.x+2'), throwsFormatException);
      expect(() => VersionInfo.parse('v1.1.0+2'), throwsFormatException);
      expect(() => VersionInfo.parse(''), throwsFormatException);
    });
  });

  group('VersionInfo.bump', () {
    final current = VersionInfo.parse('1.1.0+2');

    test('patch menaikkan patch dan build', () {
      expect(current.bump(VersionBump.patch), VersionInfo.parse('1.1.1+3'));
    });

    test('minor menaikkan minor, mereset patch, dan menaikkan build', () {
      expect(current.bump(VersionBump.minor), VersionInfo.parse('1.2.0+3'));
    });

    test('major menaikkan major, mereset minor/patch, dan menaikkan build', () {
      expect(current.bump(VersionBump.major), VersionInfo.parse('2.0.0+3'));
    });

    test('label dan deskripsi setiap jenis bump tersedia', () {
      expect(VersionBump.patch.label, 'Patch');
      expect(VersionBump.minor.label, 'Minor');
      expect(VersionBump.major.label, 'Major');
      expect(VersionBump.major.description, contains('tidak kompatibel'));
    });
  });

  group('VersionInfo.isNewerThan', () {
    test('membandingkan major lebih dulu', () {
      expect(
        VersionInfo.parse('2.0.0+0').isNewerThan(VersionInfo.parse('1.9.9+99')),
        isTrue,
      );
    });

    test('membandingkan minor lalu patch lalu build', () {
      final base = VersionInfo.parse('1.1.0+2');
      expect(VersionInfo.parse('1.2.0+0').isNewerThan(base), isTrue);
      expect(VersionInfo.parse('1.1.1+0').isNewerThan(base), isTrue);
      expect(VersionInfo.parse('1.1.0+3').isNewerThan(base), isTrue);
      expect(base.isNewerThan(VersionInfo.parse('1.1.0+2')), isFalse);
      expect(VersionInfo.parse('1.0.9+99').isNewerThan(base), isFalse);
    });
  });

  test('kesetaraan nilai dipakai untuk membandingkan versi', () {
    final a = VersionInfo.parse('1.1.0+2');
    final b = VersionInfo.parse('1.1.0+2');

    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a.toString(), '1.1.0+2');
  });
}
