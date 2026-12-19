import 'package:material_ui/material_ui.dart';

import '../theme/palette.dart';

/// Tab kedua: artefak APK/AAB yang diunggah workflow.
class ArtifactsTab extends StatelessWidget {
  const ArtifactsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      key: Key('artifacts-list'),
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ArtifactSummary(),
          SizedBox(height: 12),
          _ArtifactCard(
            key: Key('artifact-apk'),
            format: 'APK',
            fileName: 'app-release.apk',
            description: 'Instalasi langsung dan uji internal.',
            path: 'build/app/outputs/flutter-apk/',
            icon: Icons.android_rounded,
            color: Palette.success,
            softColor: Palette.successSoft,
          ),
          SizedBox(height: 10),
          _ArtifactCard(
            key: Key('artifact-aab'),
            format: 'AAB',
            fileName: 'app-release.aab',
            description: 'Format distribusi untuk alur Google Play.',
            path: 'build/app/outputs/bundle/release/',
            icon: Icons.inventory_2_rounded,
            color: Palette.indigo,
            softColor: Palette.indigoSoft,
          ),
          SizedBox(height: 12),
          _WorkflowSnippetCard(),
          SizedBox(height: 10),
          _SigningWarningCard(),
        ],
      ),
    );
  }
}

class _ArtifactSummary extends StatelessWidget {
  const _ArtifactSummary();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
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
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFCFFAFE),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.cloud_done_rounded,
              color: Palette.teal,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '2 artefak release',
                  style: TextStyle(
                    color: Palette.ink,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Diunggah oleh actions/upload-artifact@v4.',
                  style: TextStyle(
                    color: Palette.muted,
                    fontSize: 11.2,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Palette.warningSoft,
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              '7 hari',
              style: TextStyle(
                color: Palette.warning,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArtifactCard extends StatelessWidget {
  const _ArtifactCard({
    super.key,
    required this.format,
    required this.fileName,
    required this.description,
    required this.path,
    required this.icon,
    required this.color,
    required this.softColor,
  });

  final String format;
  final String fileName;
  final String description;
  final String path;
  final IconData icon;
  final Color color;
  final Color softColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: softColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: softColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        format,
                        style: TextStyle(
                          color: color,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        fileName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Palette.ink,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(
                    color: Palette.slate,
                    fontSize: 11.5,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  path,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Palette.muted,
                    fontSize: 10,
                    fontFamily: 'monospace',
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

class _WorkflowSnippetCard extends StatelessWidget {
  const _WorkflowSnippetCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.upload_file_rounded,
                color: Color(0xFF67E8F9),
                size: 17,
              ),
              SizedBox(width: 7),
              Expanded(
                child: Text(
                  'Langkah unggah artefak',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                'flutter-ci.yml',
                style: TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 9.5,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          Text(
            '- uses: actions/upload-artifact@v4\n'
            '  with:\n'
            '    name: android-builds\n'
            '    path: |\n'
            '      build/app/outputs/flutter-apk/app-release.apk\n'
            '      build/app/outputs/bundle/release/app-release.aab\n'
            '    if-no-files-found: error\n'
            '    retention-days: 7',
            style: TextStyle(
              color: Color(0xFFD6E2F5),
              fontSize: 10.2,
              height: 1.5,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }
}

class _SigningWarningCard extends StatelessWidget {
  const _SigningWarningCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Palette.warningSoft,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, color: Palette.warning, size: 20),
          SizedBox(width: 9),
          Expanded(
            child: Text(
              'Build memakai debug signing. Keystore produksi belum dibuat; '
              'signing harus lewat GitHub Actions Secrets pada workflow rilis '
              'yang dibatasi, bukan di repository.',
              style: TextStyle(
                color: Color(0xFF92400E),
                fontSize: 11.2,
                height: 1.4,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
