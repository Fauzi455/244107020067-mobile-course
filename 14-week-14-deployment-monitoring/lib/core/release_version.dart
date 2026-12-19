/// Versi kandidat rilis yang dibaca dari format `major.minor.patch+build`.
class ReleaseVersion {
  const ReleaseVersion({
    required this.major,
    required this.minor,
    required this.patch,
    required this.build,
  });

  factory ReleaseVersion.parse(String raw) {
    final match = RegExp(r'^(\d+)\.(\d+)\.(\d+)\+(\d+)$')
        .firstMatch(raw.trim());
    if (match == null) {
      throw FormatException(
        'Versi harus berbentuk major.minor.patch+build',
        raw,
      );
    }
    return ReleaseVersion(
      major: int.parse(match.group(1)!),
      minor: int.parse(match.group(2)!),
      patch: int.parse(match.group(3)!),
      build: int.parse(match.group(4)!),
    );
  }

  final int major;
  final int minor;
  final int patch;
  final int build;

  String get versionName => '$major.$minor.$patch';

  String get label => '$versionName+$build';

  /// Tag kandidat beta, misalnya `v1.2.0-beta.1`.
  String betaTag(int sequence) => 'v$versionName-beta.$sequence';

  /// Unggahan ulang kandidat: versi aplikasi tetap, build number naik.
  ReleaseVersion get nextUpload => ReleaseVersion(
    major: major,
    minor: minor,
    patch: patch,
    build: build + 1,
  );

  /// Perbaikan patch untuk kandidat berikutnya, build number juga naik.
  ReleaseVersion get nextPatch => ReleaseVersion(
    major: major,
    minor: minor,
    patch: patch + 1,
    build: build + 1,
  );

  @override
  bool operator ==(Object other) {
    return other is ReleaseVersion &&
        other.major == major &&
        other.minor == minor &&
        other.patch == patch &&
        other.build == build;
  }

  @override
  int get hashCode => Object.hash(major, minor, patch, build);

  @override
  String toString() => label;
}

/// Kandidat beta yang sedang diverifikasi pada Week 14.
const currentCandidate = ReleaseVersion(major: 1, minor: 2, patch: 0, build: 5);
