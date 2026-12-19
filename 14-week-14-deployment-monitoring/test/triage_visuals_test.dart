import 'package:flutter_test/flutter_test.dart';
import 'package:week14_deployment/presentation/widgets/triage_visuals.dart';
import 'package:week14_deployment/core/triage_policy.dart';
import 'package:week14_deployment/presentation/theme/palette.dart';

void main() {
  group('triageVisual', () {
    test('status hold memakai warna peringatan', () {
      final visual = triageVisual(TriageStatus.hold);

      expect(visual.accent, Palette.warning);
      expect(visual.soft, Palette.warningSoft);
    });

    test('status continueBeta memakai warna sukses', () {
      final visual = triageVisual(TriageStatus.continueBeta);

      expect(visual.accent, Palette.success);
      expect(visual.soft, Palette.successSoft);
    });

    test('status stopAndFix memakai warna bahaya', () {
      final visual = triageVisual(TriageStatus.stopAndFix);

      expect(visual.accent, Palette.danger);
      expect(visual.soft, Palette.dangerSoft);
    });
  });
}
