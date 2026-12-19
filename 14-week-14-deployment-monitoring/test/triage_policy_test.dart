import 'package:flutter_test/flutter_test.dart';
import 'package:week14_deployment/core/triage_policy.dart';

void main() {
  group('TriagePolicy.evaluate', () {
    test('crash fatal menghentikan perluasan beta', () {
      final decision = TriagePolicy.evaluate(
        const TriageSignals(
          fatalErrors: 2,
          firebaseVerified: true,
          productionSigningReady: true,
          testerFeedbackCollected: true,
        ),
      );

      expect(decision.status, TriageStatus.stopAndFix);
      expect(decision.title, 'Hentikan perluasan & perbaiki');
      expect(decision.summary, contains('2 crash fatal'));
      expect(decision.reasons, hasLength(3));
    });

    test('satu crash fatal sudah cukup untuk berhenti', () {
      final decision = TriagePolicy.evaluate(
        const TriageSignals(
          fatalErrors: 1,
          firebaseVerified: true,
          productionSigningReady: true,
          testerFeedbackCollected: true,
        ),
      );

      expect(decision.status, TriageStatus.stopAndFix);
    });

    test('semua sinyal lengkap melanjutkan beta terbatas', () {
      final decision = TriagePolicy.evaluate(
        const TriageSignals(
          fatalErrors: 0,
          firebaseVerified: true,
          productionSigningReady: true,
          testerFeedbackCollected: true,
        ),
      );

      expect(decision.status, TriageStatus.continueBeta);
      expect(decision.title, 'Lanjutkan beta terbatas');
      expect(decision.reasons, hasLength(3));
    });

    test('tanpa bukti apa pun menahan perluasan', () {
      final decision = TriagePolicy.evaluate(
        const TriageSignals(
          fatalErrors: 0,
          firebaseVerified: false,
          productionSigningReady: false,
          testerFeedbackCollected: false,
        ),
      );

      expect(decision.status, TriageStatus.hold);
      expect(decision.title, 'Tahan perluasan beta');
      expect(decision.reasons, hasLength(3));
      expect(decision.reasons[0], contains('Firebase'));
      expect(decision.reasons[1], contains('signing'));
      expect(decision.reasons[2], contains('umpan balik'));
    });

    test('hanya signing produksi yang kurang tetap menahan', () {
      final decision = TriagePolicy.evaluate(
        const TriageSignals(
          fatalErrors: 0,
          firebaseVerified: true,
          productionSigningReady: false,
          testerFeedbackCollected: true,
        ),
      );

      expect(decision.status, TriageStatus.hold);
      expect(decision.reasons, hasLength(1));
      expect(decision.reasons.single, contains('signing'));
    });

    test('hanya dashboard yang belum terverifikasi tetap menahan', () {
      final decision = TriagePolicy.evaluate(
        const TriageSignals(
          fatalErrors: 0,
          firebaseVerified: false,
          productionSigningReady: true,
          testerFeedbackCollected: true,
        ),
      );

      expect(decision.status, TriageStatus.hold);
      expect(decision.reasons.single, contains('Firebase'));
    });

    test('hanya umpan balik tester yang kurang tetap menahan', () {
      final decision = TriagePolicy.evaluate(
        const TriageSignals(
          fatalErrors: 0,
          firebaseVerified: true,
          productionSigningReady: true,
          testerFeedbackCollected: false,
        ),
      );

      expect(decision.status, TriageStatus.hold);
      expect(decision.reasons.single, contains('umpan balik'));
    });
  });
}
