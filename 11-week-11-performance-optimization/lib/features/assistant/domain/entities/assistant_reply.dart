// REPLY entity: hasil satu percakapan dengan asisten.
//
// `source` wajib diisi agar UI tidak mengklaim jawaban model padahal berasal
// dari cache atau fallback lokal.

import 'assistant_message.dart';

class AssistantReply {
  const AssistantReply({required this.text, required this.source, this.note});

  final String text;
  final AssistantReplySource source;

  /// Penjelasan singkat untuk pengguna, mis. "API key belum diatur".
  final String? note;

  @override
  String toString() => 'AssistantReply(${source.name}: $text)';
}
