import 'package:flutter_test/flutter_test.dart';
import 'package:week14_deployment/core/release_version.dart';

void main() {
  group('ReleaseVersion.parse', () {
    test('membaca versi dan build yang valid', () {
      final version = ReleaseVersion.parse('1.2.0+5');

      expect(version.major, 1);
      expect(version.minor, 2);
      expect(version.patch, 0);
      expect(version.build, 5);
      expect(version.versionName, '1.2.0');
      expect(version.label, '1.2.0+5');
    });

    test('mengabaikan spasi di awal dan akhir', () {
      expect(
        ReleaseVersion.parse('  2.0.3+11  '),
        const ReleaseVersion(major: 2, minor: 0, patch: 3, build: 11),
      );
    });

    test('menolak format tanpa build number', () {
      expect(() => ReleaseVersion.parse('1.2.0'), throwsFormatException);
    });

    test('menolak format dengan karakter tambahan', () {
      expect(() => ReleaseVersion.parse('1.2.0+5-beta'), throwsFormatException);
    });

    test('menolak versi kosong', () {
      expect(() => ReleaseVersion.parse(''), throwsFormatException);
    });
  });

  group('ReleaseVersion turunan', () {
    const version = ReleaseVersion(major: 1, minor: 2, patch: 0, build: 5);

    test('tag beta memakai nomor urut', () {
      expect(version.betaTag(1), 'v1.2.0-beta.1');
      expect(version.betaTag(7), 'v1.2.0-beta.7');
    });

    test('unggahan ulang hanya menaikkan build number', () {
      expect(
        version.nextUpload,
        const ReleaseVersion(major: 1, minor: 2, patch: 0, build: 6),
      );
      expect(version.nextUpload.versionName, version.versionName);
    });

    test('perbaikan patch menaikkan patch dan build', () {
      expect(
        version.nextPatch,
        const ReleaseVersion(major: 1, minor: 2, patch: 1, build: 6),
      );
    });
  });

  group('ReleaseVersion kesetaraan', () {
    test('dua objek dengan nilai sama dianggap sama', () {
      const a = ReleaseVersion(major: 1, minor: 2, patch: 0, build: 5);
      const b = ReleaseVersion(major: 1, minor: 2, patch: 0, build: 5);

      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('build number berbeda membuat objek berbeda', () {
      const a = ReleaseVersion(major: 1, minor: 2, patch: 0, build: 5);
      const b = ReleaseVersion(major: 1, minor: 2, patch: 0, build: 6);

      expect(a, isNot(b));
    });

    test('toString memakai label lengkap', () {
      const version = ReleaseVersion(major: 1, minor: 2, patch: 0, build: 5);

      expect(version.toString(), '1.2.0+5');
    });

    test('kandidat saat ini adalah 1.2.0+5', () {
      expect(currentCandidate.label, '1.2.0+5');
      expect(currentCandidate.betaTag(1), 'v1.2.0-beta.1');
    });
  });
}
