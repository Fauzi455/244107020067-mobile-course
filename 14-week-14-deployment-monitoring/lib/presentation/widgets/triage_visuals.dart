import 'package:material_ui/material_ui.dart';

import '../../core/triage_policy.dart';
import '../theme/palette.dart';

typedef TriageVisual = ({
  Color accent,
  Color soft,
  Color border,
  IconData icon,
});

TriageVisual triageVisual(TriageStatus status) => switch (status) {
  TriageStatus.hold => (
    accent: Palette.warning,
    soft: Palette.warningSoft,
    border: const Color(0xFFFCD34D),
    icon: Icons.pause_circle_filled_rounded,
  ),
  TriageStatus.continueBeta => (
    accent: Palette.success,
    soft: Palette.successSoft,
    border: const Color(0xFF86EFAC),
    icon: Icons.play_circle_fill_rounded,
  ),
  TriageStatus.stopAndFix => (
    accent: Palette.danger,
    soft: Palette.dangerSoft,
    border: const Color(0xFFFCA5A5),
    icon: Icons.report_rounded,
  ),
};
