// IMPLEMENTASI kontrak AssistantRepository (data layer).
//
// Urutan keputusan:
//   1. mode lokal dipaksa? -> fallback lokal
//   2. API key tidak ada / gagal dibaca? -> fallback lokal + catatan
//   3. pertanyaan pernah dijawab? -> cache sesi
//   4. panggil Gemini; sukses -> simpan cache
//   5. Gemini error/timeout -> fallback lokal + catatan ramah
//
// Exception HTTP tidak pernah bocor ke presentation.

import '../../../../core/failures.dart';
import '../../domain/entities/assistant_message.dart';
import '../../domain/entities/assistant_reply.dart';
import '../../domain/repositories/assistant_repository.dart';
import '../../domain/usecases/build_assistant_prompt.dart';
import '../datasources/api_key_store.dart';
import '../datasources/assistant_cache.dart';
import '../datasources/gemini_remote_datasource.dart';
import '../datasources/local_assistant_datasource.dart';

class AssistantRepositoryImpl implements AssistantRepository {
  AssistantRepositoryImpl({
    required this.remote,
    required this.local,
    required this.keyStore,
    required this.cache,
  });

  final AssistantRemoteDataSource remote;
  final LocalAssistantDataSource local;
  final ApiKeyStore keyStore;
  final AssistantCache cache;

  @override
  Future<({AssistantReply? reply, Failure? failure})> ask({
    required AssistantPrompt prompt,
    required String question,
    required bool forceOffline,
  }) async {
    if (forceOffline) {
      return _localReply(
        question,
        note: 'Mode lokal dipaksa untuk demo. Tidak ada data yang dikirim.',
      );
    }

    String? apiKey;
    String? keyNote;
    try {
      apiKey = await keyStore.read();
    } catch (_) {
      keyNote =
          'API key tidak dapat dibaca dari secure storage. '
          'Jawaban ini dari mode lokal.';
    }

    if (keyNote != null) {
      return _localReply(question, note: keyNote);
    }

    if (apiKey == null || apiKey.trim().isEmpty) {
      return _localReply(
        question,
        note:
            'API key belum diatur. Jawaban ini dari mode lokal, '
            'tanpa mengirim data ke internet.',
      );
    }

    final cached = cache.get(question);
    if (cached != null) {
      return (
        reply: AssistantReply(
          text: cached,
          source: AssistantReplySource.cache,
          note: 'Jawaban dari cache sesi; tidak ada request baru.',
        ),
        failure: null,
      );
    }

    try {
      final text = await remote.generate(prompt, apiKey.trim());
      cache.put(question, text);
      return (
        reply: AssistantReply(text: text, source: AssistantReplySource.gemini),
        failure: null,
      );
    } catch (_) {
      return _localReply(
        question,
        note:
            'Layanan AI tidak dapat dihubungi. Jawaban ini dari mode lokal; '
            'periksa koneksi atau API key lalu coba lagi.',
      );
    }
  }

  @override
  Future<({bool configured, Failure? failure})> keyStatus() async {
    try {
      final key = await keyStore.read();
      return (configured: key != null && key.trim().isNotEmpty, failure: null);
    } catch (e) {
      return (
        configured: false,
        failure: LocalFailure('Gagal membaca API key: $e'),
      );
    }
  }

  @override
  Future<Failure?> saveApiKey(String apiKey) async {
    final value = apiKey.trim();
    if (value.length < 10) {
      return const ValidationFailure(
        'API key terlihat terlalu pendek. Periksa kembali kunci dari Google AI Studio.',
      );
    }
    try {
      await keyStore.write(value);
      return null;
    } catch (e) {
      return LocalFailure('Gagal menyimpan API key ke secure storage: $e');
    }
  }

  @override
  Future<Failure?> clearApiKey() async {
    try {
      await keyStore.delete();
      cache.clear();
      return null;
    } catch (e) {
      return LocalFailure('Gagal menghapus API key: $e');
    }
  }

  ({AssistantReply? reply, Failure? failure}) _localReply(
    String question, {
    required String note,
  }) {
    return (
      reply: AssistantReply(
        text: local.answer(question),
        source: AssistantReplySource.localFallback,
        note: note,
      ),
      failure: null,
    );
  }
}
