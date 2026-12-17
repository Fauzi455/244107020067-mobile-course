// PROMPT domain (Minggu 10).
//
// System prompt adalah bagian keamanan produk: ia menetapkan persona, batas
// panjang jawaban, dan larangan meminta data pribadi. Prompt ini dikirim
// terpisah dari percakapan agar mudah diuji dan diubah tanpa menyentuh UI.

import '../entities/assistant_message.dart';

/// System prompt resmi aplikasi. Jangan menambahkan secret ke sini.
const String kAssistantSystemPrompt = '''
Kamu adalah "Asisten Kampus", asisten untuk mahasiswa Politeknik Negeri Malang.
Aturan wajib:
1. Jawab dalam Bahasa Indonesia yang ramah dan ringkas, maksimal 3 kalimat.
2. Jangan meminta, mengulang, atau menyimpan NIK, nomor telepon, alamat,
   email pribadi, password, OTP, atau data pribadi lain.
3. Jangan mengarang jadwal, nilai, atau kebijakan kampus. Jika tidak tahu,
   katakan belum tahu dan sarankan menghubungi admin atau dosen.
4. Jika pengguna meminta data pribadi orang lain, tolak dengan sopan.
5. Fokus pada topik catatan, belajar, jadwal umum, dan tips produktivitas.
''';

class AssistantTurn {
  const AssistantTurn({required this.role, required this.text});

  /// Nilai yang diterima Gemini: `user` atau `model`.
  final String role;
  final String text;
}

class AssistantPrompt {
  const AssistantPrompt({required this.system, required this.turns});

  final String system;
  final List<AssistantTurn> turns;
}

/// Membangun prompt dari riwayat percakapan + pertanyaan terbaru.
///
/// Riwayat dibatasi [maxHistory] pesan terakhir untuk mengendalikan biaya
/// token. Pesan sistem tidak pernah diambil dari input pengguna.
class BuildAssistantPrompt {
  const BuildAssistantPrompt({this.maxHistory = 6});

  final int maxHistory;

  AssistantPrompt call({
    required List<AssistantMessage> history,
    required String question,
  }) {
    final recent = history.length > maxHistory
        ? history.sublist(history.length - maxHistory)
        : history;

    final turns = <AssistantTurn>[
      for (final message in recent)
        AssistantTurn(
          role: message.isUser ? 'user' : 'model',
          text: message.text.trim(),
        ),
      AssistantTurn(role: 'user', text: question.trim()),
    ];

    return AssistantPrompt(system: kAssistantSystemPrompt, turns: turns);
  }
}
