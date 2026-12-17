// ENTITY pesan asisten (Minggu 10).
//
// Murni Dart: tidak tahu Flutter, HTTP, atau secure storage. Entity ini dipakai
// domain (prompt builder), data (mapping ke API), dan presentation (bubble).

enum AssistantRole { user, assistant }

/// Asal jawaban asisten, ditampilkan di bubble agar pengguna tahu kualitasnya.
enum AssistantReplySource { gemini, cache, localFallback }

class AssistantMessage {
  const AssistantMessage({
    required this.role,
    required this.text,
    required this.createdAt,
    this.source,
    this.note,
  });

  final AssistantRole role;
  final String text;
  final DateTime createdAt;

  /// Hanya terisi untuk pesan asisten.
  final AssistantReplySource? source;

  /// Catatan kecil, mis. alasan memakai mode lokal.
  final String? note;

  bool get isUser => role == AssistantRole.user;

  factory AssistantMessage.user(String text, {DateTime? at}) {
    return AssistantMessage(
      role: AssistantRole.user,
      text: text,
      createdAt: at ?? DateTime.now(),
    );
  }

  factory AssistantMessage.assistant(
    String text, {
    required AssistantReplySource source,
    String? note,
    DateTime? at,
  }) {
    return AssistantMessage(
      role: AssistantRole.assistant,
      text: text,
      createdAt: at ?? DateTime.now(),
      source: source,
      note: note,
    );
  }

  @override
  String toString() => 'AssistantMessage(${role.name}: $text)';
}
