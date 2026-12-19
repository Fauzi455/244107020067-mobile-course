/// Informasi versi aplikasi dengan format `MAJOR.MINOR.PATCH+BUILD`.
///
/// Aturan yang dipakai mengikuti Semantic Versioning dan konvensi build number
/// Flutter:
/// - major naik untuk perubahan yang tidak kompatibel,
/// - minor naik untuk fitur baru yang kompatibel,
/// - patch naik untuk perbaikan,
/// - build selalu naik untuk setiap unggahan baru.
enum VersionBump { patch, minor, major }

extension VersionBumpLabel on VersionBump {
  String get label => switch (this) {
    VersionBump.patch => 'Patch',
    VersionBump.minor => 'Minor',
    VersionBump.major => 'Major',
  };

  String get description => switch (this) {
    VersionBump.patch => 'Perbaikan yang kompatibel.',
    VersionBump.minor => 'Fitur baru yang kompatibel.',
    VersionBump.major => 'Perubahan yang tidak kompatibel.',
  };
}

class VersionInfo {
  const VersionInfo({
    required this.major,
    required this.minor,
    required this.patch,
    required this.build,
  });

  /// Membaca string seperti `1.1.0+2` dari `pubspec.yaml`.
  ///
  /// Melempar [FormatException] bila format tidak sesuai agar kesalahan versi
  /// tidak lolos diam-diam ke artefak rilis.
  factory VersionInfo.parse(String raw) {
    final match = RegExp(r'^(\d+)\.(\d+)\.(\d+)\+(\d+)$')
        .firstMatch(raw.trim());
    if (match == null) {
      throw const FormatException(
        'Format versi harus MAJOR.MINOR.PATCH+BUILD, contoh 1.1.0+2.',
      );
    }

    return VersionInfo(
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

  String get tag => 'v$versionName';

  String get label => '$versionName+$build';

  /// Versi berikutnya sesuai jenis perubahan. Build number selalu bertambah.
  VersionInfo bump(VersionBump type) {
    final nextBuild = build + 1;
    return switch (type) {
      VersionBump.major => VersionInfo(
        major: major + 1,
        minor: 0,
        patch: 0,
        build: nextBuild,
      ),
      VersionBump.minor => VersionInfo(
        major: major,
        minor: minor + 1,
        patch: 0,
        build: nextBuild,
      ),
      VersionBump.patch => VersionInfo(
        major: major,
        minor: minor,
        patch: patch + 1,
        build: nextBuild,
      ),
    };
  }

  bool isNewerThan(VersionInfo other) {
    if (major != other.major) return major > other.major;
    if (minor != other.minor) return minor > other.minor;
    if (patch != other.patch) return patch > other.patch;
    return build > other.build;
  }

  @override
  bool operator ==(Object other) =>
      other is VersionInfo &&
      other.major == major &&
      other.minor == minor &&
      other.patch == patch &&
      other.build == build;

  @override
  int get hashCode => Object.hash(major, minor, patch, build);

  @override
  String toString() => label;
}

/// Versi yang sedang dikembangkan pada Week 13.
///
/// Nilai ini harus sama dengan `version:` di `pubspec.yaml`.
const currentRelease = VersionInfo(major: 1, minor: 1, patch: 0, build: 2);
