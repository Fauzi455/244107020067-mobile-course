import 'package:material_ui/material_ui.dart';

import '../../core/version_info.dart';
import '../theme/palette.dart';

/// Kepala aplikasi: nama, konteks minggu, dan badge versi.
class ReleaseHeader extends StatelessWidget {
  const ReleaseHeader({super.key, required this.version});

  final VersionInfo version;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Rilis Board',
                  style: textTheme.headlineSmall?.copyWith(
                    color: Palette.ink,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                    height: 1.05,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Week 13 · CI/CD Automation',
                  style: textTheme.bodySmall?.copyWith(
                    color: Palette.slate,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: const Color(0xFFCFFAFE),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: const Color(0xFFA5F3FC)),
            ),
            child: Text(
              version.label,
              style: const TextStyle(
                color: Palette.teal,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.2,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
