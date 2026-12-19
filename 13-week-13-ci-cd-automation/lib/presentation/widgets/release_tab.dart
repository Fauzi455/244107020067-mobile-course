import 'package:material_ui/material_ui.dart';

import '../../core/version_info.dart';
import '../theme/palette.dart';
import 'release_notes_sheet.dart';

/// Tab ketiga: versioning, checklist rahasia, dan risiko rilis.
class ReleaseTab extends StatefulWidget {
  const ReleaseTab({super.key, required this.version});

  final VersionInfo version;

  @override
  State<ReleaseTab> createState() => _ReleaseTabState();
}

class _ReleaseTabState extends State<ReleaseTab> {
  VersionBump _selectedBump = VersionBump.minor;

  Future<void> _openReleaseNotes() {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const ReleaseNotesSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nextVersion = widget.version.bump(_selectedBump);

    return SingleChildScrollView(
      key: const Key('release-list'),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _VersionCard(version: widget.version, onShowNotes: _openReleaseNotes),
          const SizedBox(height: 12),
          _NextVersionCard(
            selectedBump: _selectedBump,
            nextVersion: nextVersion,
            onChanged: (bump) => setState(() => _selectedBump = bump),
          ),
          const SizedBox(height: 12),
          const _SecretsCard(),
          const SizedBox(height: 12),
          const _RisksCard(),
        ],
      ),
    );
  }
}

class _VersionCard extends StatelessWidget {
  const _VersionCard({required this.version, required this.onShowNotes});

  final VersionInfo version;
  final VoidCallback onShowNotes;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Palette.line),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFCFFAFE),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.sell_rounded,
                  color: Palette.teal,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Versi saat ini',
                      style: TextStyle(
                        color: Palette.ink,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'pubspec.yaml · semantic versioning',
                      style: TextStyle(
                        color: Palette.muted,
                        fontSize: 10.8,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFCFFAFE),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  version.label,
                  style: const TextStyle(
                    color: Palette.teal,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(
                child: _VersionPart(
                  label: 'MAJOR',
                  value: '${version.major}',
                  hint: 'breaking',
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _VersionPart(
                  label: 'MINOR',
                  value: '${version.minor}',
                  hint: 'fitur baru',
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _VersionPart(
                  label: 'PATCH',
                  value: '${version.patch}',
                  hint: 'perbaikan',
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _VersionPart(
                  label: 'BUILD',
                  value: '${version.build}',
                  hint: 'selalu naik',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const Key('release-notes-button'),
              onPressed: onShowNotes,
              style: OutlinedButton.styleFrom(
                foregroundColor: Palette.teal,
                side: const BorderSide(color: Color(0xFFA5F3FC)),
                backgroundColor: const Color(0xFFF0FDFF),
                minimumSize: const Size(0, 38),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                textStyle: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.receipt_long_rounded, size: 17),
              label: const Text('Lihat catatan rilis v1.1.0'),
            ),
          ),
        ],
      ),
    );
  }
}

class _VersionPart extends StatelessWidget {
  const _VersionPart({
    required this.label,
    required this.value,
    required this.hint,
  });

  final String label;
  final String value;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Palette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Palette.muted,
              fontSize: 8.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.7,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              color: Palette.ink,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
          Text(
            hint,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Palette.muted,
              fontSize: 8.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _NextVersionCard extends StatelessWidget {
  const _NextVersionCard({
    required this.selectedBump,
    required this.nextVersion,
    required this.onChanged,
  });

  final VersionBump selectedBump;
  final VersionInfo nextVersion;
  final ValueChanged<VersionBump> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Palette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Rencana versi berikutnya',
            style: TextStyle(
              color: Palette.ink,
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Pilih jenis perubahan; build number selalu bertambah.',
            style: TextStyle(color: Palette.muted, fontSize: 11),
          ),
          const SizedBox(height: 11),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<VersionBump>(
              key: const Key('version-bump-selector'),
              showSelectedIcon: false,
              segments: [
                for (final bump in VersionBump.values)
                  ButtonSegment<VersionBump>(
                    value: bump,
                    label: Text(bump.label),
                  ),
              ],
              selected: {selectedBump},
              onSelectionChanged: (selection) => onChanged(selection.first),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDFA),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF99F6E4)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'VERSI BERIKUTNYA',
                        style: TextStyle(
                          color: Palette.teal,
                          fontSize: 8.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.9,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        nextVersion.label,
                        key: const Key('next-version-result'),
                        style: const TextStyle(
                          color: Palette.ink,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'monospace',
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${selectedBump.description} Tag ${nextVersion.tag}.',
                        style: const TextStyle(
                          color: Palette.slate,
                          fontSize: 10.5,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Palette.surface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: const Color(0xFF99F6E4)),
                  ),
                  child: Text(
                    nextVersion.tag,
                    style: const TextStyle(
                      color: Palette.teal,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SecretsCard extends StatelessWidget {
  const _SecretsCard();

  static const _items = <(String, String)>[
    (
      'Keystore, .env, dan key.properties tidak masuk repo',
      'Diperiksa dengan tool/check_secrets.dart.',
    ),
    (
      'Token dan password hanya lewat GitHub Actions Secrets',
      'Pull request dari fork tidak mendapat akses secrets.',
    ),
    (
      'Secret tidak dicetak ke log',
      'Gunakan secrets.* dan masking bawaan Actions.',
    ),
    (
      '--dart-define bukan tempat secret',
      'Nilai yang dikompilasi dapat diekstrak dari aplikasi.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Palette.line),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: Palette.successSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.verified_user_rounded,
                  color: Palette.success,
                  size: 18,
                ),
              ),
              const SizedBox(width: 9),
              const Expanded(
                child: Text(
                  'Rahasia & konfigurasi',
                  style: TextStyle(
                    color: Palette.ink,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Palette.successSoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'Checklist',
                  style: TextStyle(
                    color: Palette.success,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          for (var i = 0; i < _items.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            _SecretItem(
              key: Key('secret-item-$i'),
              title: _items[i].$1,
              subtitle: _items[i].$2,
            ),
          ],
        ],
      ),
    );
  }
}

class _SecretItem extends StatelessWidget {
  const _SecretItem({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: const BoxDecoration(
            color: Palette.successSoft,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_rounded,
            color: Palette.success,
            size: 14,
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Palette.ink,
                  fontSize: 11.8,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Palette.muted,
                  fontSize: 10.3,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RisksCard extends StatelessWidget {
  const _RisksCard();

  static const _risks = <String>[
    'Signing produksi belum dikonfigurasi; artefak memakai debug key.',
    'Action pihak ketiga dipatok ke tag mayor, bukan commit SHA.',
    'Uji asap APK release pada perangkat belum dijalankan.',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Palette.warningSoft,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.report_gmailerrorred_rounded,
                color: Palette.warning,
                size: 19,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Risiko yang belum ditangani',
                  style: TextStyle(
                    color: Color(0xFF92400E),
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final risk in _risks)
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 5),
                    child: Icon(
                      Icons.circle,
                      size: 4,
                      color: Color(0xFFB45309),
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      risk,
                      style: const TextStyle(
                        color: Color(0xFF92400E),
                        fontSize: 11,
                        height: 1.35,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
