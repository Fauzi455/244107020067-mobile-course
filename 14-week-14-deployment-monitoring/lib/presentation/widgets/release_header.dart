import 'package:material_ui/material_ui.dart';

import '../../core/release_version.dart';
import '../theme/palette.dart';

/// Kepala aplikasi: nama, konteks minggu, dan badge versi kandidat.
class ReleaseHeader extends StatelessWidget {
  const ReleaseHeader({super.key, required this.version});

  final ReleaseVersion version;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Palette.primary,
              borderRadius: BorderRadius.circular(13),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33C2410C),
                  blurRadius: 12,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: const Icon(
              Icons.monitor_heart_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Beta Pulse',
                  style: textTheme.headlineSmall?.copyWith(
                    color: Palette.ink,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                    height: 1.05,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Week 14 · Deployment & Monitoring',
                  style: textTheme.bodySmall?.copyWith(
                    color: Palette.slate,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: BoxDecoration(
              color: Palette.primarySoft,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: Palette.primaryBorder),
            ),
            child: Text(
              version.label,
              style: const TextStyle(
                color: Palette.primaryDark,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
