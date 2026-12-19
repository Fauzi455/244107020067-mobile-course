import 'package:material_ui/material_ui.dart';

import '../../core/release_version.dart';
import '../../data/release_snapshot.dart';
import '../theme/palette.dart';

/// Tab pertama: kandidat beta, checklist preflight, dan versioning.
class CandidateTab extends StatelessWidget {
  const CandidateTab({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: const Key('candidate-scroll'),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _CandidateHero(version: currentCandidate),
          const SizedBox(height: 16),
          _SectionTitle(
            title: 'Preflight lokal',
            badge: '${preflightItems.length}/${preflightItems.length} lulus',
          ),
          const SizedBox(height: 3),
          const Text(
            'Perintah yang sama dengan pemeriksaan kandidat rilis minggu ini.',
            style: TextStyle(color: Palette.muted, fontSize: 12, height: 1.35),
          ),
          const SizedBox(height: 10),
          for (final item in preflightItems)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _PreflightTile(item: item),
            ),
          const SizedBox(height: 4),
          const _ChangesCard(),
          const SizedBox(height: 12),
          const _VersioningCard(version: currentCandidate),
          const SizedBox(height: 12),
          const _EvidenceNote(),
        ],
      ),
    );
  }
}

class _CandidateHero extends StatelessWidget {
  const _CandidateHero({required this.version});

  final ReleaseVersion version;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('candidate-hero'),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Palette.navy, Palette.navySoft],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x331E293B),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0x33FB923C),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0x66FDBA74)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.rocket_launch_rounded,
                      color: Color(0xFFFDBA74),
                      size: 13,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'KANDIDAT BETA',
                      style: TextStyle(
                        color: Color(0xFFFFEDD5),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.9,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.public_rounded,
                color: Color(0xFF94A3B8),
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            version.label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.1,
              height: 1.05,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            '${version.betaTag(1)} · uji internal terbatas',
            style: const TextStyle(
              color: Color(0xFFCBD5E1),
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _HeroPill(
                icon: Icons.task_alt_rounded,
                label:
                    '${preflightItems.length}/${preflightItems.length} preflight',
                iconColor: const Color(0xFF86EFAC),
              ),
              const _HeroPill(
                icon: Icons.key_off_rounded,
                label: 'Signing debug',
                iconColor: Color(0xFFFCD34D),
              ),
              const _HeroPill(
                icon: Icons.memory_rounded,
                label: 'Log lokal',
                iconColor: Color(0xFF93C5FD),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroPill extends StatelessWidget {
  const _HeroPill({
    required this.icon,
    required this.label,
    required this.iconColor,
  });

  final IconData icon;
  final String label;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0x1FFFFFFF),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0x33FFFFFF)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 13),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFFF8FAFC),
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.badge});

  final String title;
  final String badge;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Palette.ink,
            fontSize: 14.5,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: Palette.successSoft,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            badge,
            style: const TextStyle(
              color: Palette.success,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _PreflightTile extends StatelessWidget {
  const _PreflightTile({required this.item});

  final PreflightItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: Key('preflight-${item.id}'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Palette.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: const BoxDecoration(
              color: Palette.successSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              color: Palette.success,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.label,
                  style: const TextStyle(
                    color: Palette.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.command,
                  style: const TextStyle(
                    color: Palette.muted,
                    fontSize: 10.5,
                    fontFamily: 'monospace',
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                'Lulus',
                style: TextStyle(
                  color: Palette.success,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 96),
                child: Text(
                  item.result,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    color: Palette.muted,
                    fontSize: 9.5,
                    height: 1.25,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChangesCard extends StatelessWidget {
  const _ChangesCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Palette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                color: Palette.primary,
                size: 17,
              ),
              SizedBox(width: 7),
              Text(
                'Perubahan di beta ini',
                style: TextStyle(
                  color: Palette.ink,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final change in releaseChanges)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 5),
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      color: Palette.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      change,
                      style: const TextStyle(
                        color: Palette.slate,
                        fontSize: 12.5,
                        height: 1.38,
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

class _VersioningCard extends StatelessWidget {
  const _VersioningCard({required this.version});

  final ReleaseVersion version;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Palette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.sell_rounded, color: Palette.primary, size: 17),
              SizedBox(width: 7),
              Text(
                'Versioning kandidat',
                style: TextStyle(
                  color: Palette.ink,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _VersionBox(
                  label: 'VERSI APLIKASI',
                  value: version.versionName,
                  caption: 'semantic versioning',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _VersionBox(
                  label: 'BUILD',
                  value: '${version.build}',
                  caption: 'naik tiap unggahan',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _VersionBox(
                  label: 'TAG BETA',
                  value: version.betaTag(1),
                  caption: 'kandidat uji internal',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
            decoration: BoxDecoration(
              color: Palette.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Unggahan ulang berikutnya: ${version.nextUpload.label} '
              '(build +1, versi tetap). Perbaikan patch: '
              '${version.nextPatch.label}.',
              style: const TextStyle(
                color: Palette.primaryDark,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VersionBox extends StatelessWidget {
  const _VersionBox({
    required this.label,
    required this.value,
    required this.caption,
  });

  final String label;
  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Palette.background,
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
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Palette.ink,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            caption,
            style: const TextStyle(
              color: Palette.muted,
              fontSize: 9,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _EvidenceNote extends StatelessWidget {
  const _EvidenceNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1E6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Palette.line),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.fact_check_outlined, color: Palette.primaryDark, size: 17),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Bukti perintah, ukuran, SHA-256, dan log lokal tersimpan di '
              'docs/verification serta dirangkum di docs/release-report.md.',
              style: TextStyle(
                color: Palette.primaryDark,
                fontSize: 11.5,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
