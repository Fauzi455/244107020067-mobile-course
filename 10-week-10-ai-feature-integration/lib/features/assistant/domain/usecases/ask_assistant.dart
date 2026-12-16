// USE CASE AskAssistant (Minggu 10).
//
// Urutan aturan sebelum menyentuh jaringan:
//   1. pertanyaan tidak boleh kosong;
//   2. data pribadi tidak boleh dikirim;
//   3. prompt dibangun dengan system prompt tetap;
//   4. repository memilih Gemini / cache / fallback lokal.

import '../../../../core/failures.dart';
import '../entities/assistant_message.dart';
import '../entities/assistant_reply.dart';
import '../repositories/assistant_repository.dart';
import 'build_assistant_prompt.dart';
import 'sensitive_data_guard.dart';

class AskAssistant {
  const AskAssistant(this._repository, this._promptBuilder);

  final AssistantRepository _repository;
  final BuildAssistantPrompt _promptBuilder;

  Future<({AssistantReply? reply, Failure? failure})> call({
    required List<AssistantMessage> history,
    required String question,
    required bool forceOffline,
  }) async {
    final trimmed = question.trim();
    if (trimmed.isEmpty) {
      return (
        reply: null,
        failure: const ValidationFailure('Pertanyaan tidak boleh kosong.'),
      );
    }

    final hit = detectSensitiveData(trimmed);
    if (hit != null) {
      return (reply: null, failure: ValidationFailure(hit.message));
    }

    final prompt = _promptBuilder(history: history, question: trimmed);
    return _repository.ask(
      prompt: prompt,
      question: trimmed,
      forceOffline: forceOffline,
    );
  }
}
