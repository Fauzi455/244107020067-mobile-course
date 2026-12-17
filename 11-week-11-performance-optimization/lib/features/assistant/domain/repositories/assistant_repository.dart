// KONTRAK repository asisten (domain).
//
// Presentation hanya mengenal interface ini. Implementasi HTTP, secure
// storage, cache, dan fallback ada di layer data.

import '../../../../core/failures.dart';
import '../entities/assistant_reply.dart';
import '../usecases/build_assistant_prompt.dart';

abstract class AssistantRepository {
  /// Mengirim prompt ke Gemini atau fallback lokal.
  ///
  /// Kegagalan jaringan TIDAK dilempar ke UI: repository mengembalikan
  /// jawaban lokal beserta `note` agar pengalaman pengguna tetap jalan.
  Future<({AssistantReply? reply, Failure? failure})> ask({
    required AssistantPrompt prompt,
    required String question,
    required bool forceOffline,
  });

  /// Apakah API key sudah tersimpan di secure storage.
  Future<({bool configured, Failure? failure})> keyStatus();

  Future<Failure?> saveApiKey(String apiKey);

  Future<Failure?> clearApiKey();
}
