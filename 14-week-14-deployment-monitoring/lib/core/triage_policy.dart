/// Keputusan triage untuk perluasan pengujian beta.
enum TriageStatus { hold, continueBeta, stopAndFix }

/// Sinyal yang dipakai untuk menilai kesiapan perluasan beta.
class TriageSignals {
  const TriageSignals({
    required this.fatalErrors,
    required this.firebaseVerified,
    required this.productionSigningReady,
    required this.testerFeedbackCollected,
  });

  final int fatalErrors;
  final bool firebaseVerified;
  final bool productionSigningReady;
  final bool testerFeedbackCollected;
}

/// Hasil evaluasi triage beserta alasan yang dapat ditampilkan.
class TriageDecision {
  const TriageDecision({
    required this.status,
    required this.title,
    required this.summary,
    required this.reasons,
  });

  final TriageStatus status;
  final String title;
  final String summary;
  final List<String> reasons;
}

/// Aturan keputusan yang sama dipakai aplikasi dan pengujian.
class TriagePolicy {
  const TriagePolicy._();

  static TriageDecision evaluate(TriageSignals signals) {
    if (signals.fatalErrors > 0) {
      return TriageDecision(
        status: TriageStatus.stopAndFix,
        title: 'Hentikan perluasan & perbaiki',
        summary:
            '${signals.fatalErrors} crash fatal tercatat pada sesi ini. '
            'Perbaiki dan rilis build baru sebelum mengundang tester lain.',
        reasons: const <String>[
          'Reproduksi crash fatal dari stack trace pada build yang sama.',
          'Naikkan build number setelah perbaikan dan ulangi preflight.',
          'Tahan perluasan sampai build perbaikan lolos pengujian perangkat.',
        ],
      );
    }

    final blockers = <String>[
      if (!signals.firebaseVerified)
        'Dashboard Firebase Analytics/Crashlytics belum terverifikasi '
            '(saat ini memakai log lokal).',
      if (!signals.productionSigningReady)
        'Build masih memakai debug signing; signing produksi belum siap.',
      if (!signals.testerFeedbackCollected)
        'Belum ada umpan balik tester eksternal dari perangkat uji.',
    ];

    if (blockers.isEmpty) {
      return const TriageDecision(
        status: TriageStatus.continueBeta,
        title: 'Lanjutkan beta terbatas',
        summary:
            'Semua sinyal minimum tersedia. Perluas undangan secara bertahap '
            'sambil tetap memantau crash dan event.',
        reasons: <String>[
          'Dashboard Firebase terverifikasi untuk versi kandidat.',
          'Artefak memakai signing produksi yang aman.',
          'Umpan balik tester internal sudah tercatat.',
        ],
      );
    }

    return TriageDecision(
      status: TriageStatus.hold,
      title: 'Tahan perluasan beta',
      summary:
          'Bukti minimum belum lengkap. Kandidat boleh diuji terbatas secara '
          'lokal, tetapi belum diperluas ke tester eksternal.',
      reasons: blockers,
    );
  }
}
