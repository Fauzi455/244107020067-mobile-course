// WIRING DI + STATE fitur assistant (Minggu 10).
//
//   http.Client -> GeminiRemoteDataSource (data)
//   SecureApiKeyStore / LocalAssistantDataSource / AssistantCache (data)
//        -> AssistantRepositoryImpl implements AssistantRepository (domain)
//        -> BuildAssistantPrompt + AskAssistant (domain)
//        -> AssistantController (presentation)
//
// API key tidak pernah masuk state UI dan tidak pernah ditulis ke log.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../data/datasources/api_key_store.dart';
import '../../data/datasources/assistant_cache.dart';
import '../../data/datasources/gemini_remote_datasource.dart';
import '../../data/datasources/local_assistant_datasource.dart';
import '../../data/repositories/assistant_repository_impl.dart';
import '../../domain/entities/assistant_message.dart';
import '../../domain/repositories/assistant_repository.dart';
import '../../domain/usecases/ask_assistant.dart';
import '../../domain/usecases/assistant_quota.dart';
import '../../domain/usecases/build_assistant_prompt.dart';
import '../../domain/usecases/sensitive_data_guard.dart';

// --- Data layer ------------------------------------------------------------

final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final remoteAssistantProvider = Provider<AssistantRemoteDataSource>(
  (ref) => GeminiRemoteDataSource(client: ref.watch(httpClientProvider)),
);

final localAssistantProvider = Provider<LocalAssistantDataSource>(
  (ref) => const LocalAssistantDataSource(),
);

final apiKeyStoreProvider = Provider<ApiKeyStore>((ref) => SecureApiKeyStore());

final assistantCacheProvider = Provider<AssistantCache>(
  (ref) => AssistantCache(),
);

final assistantRepositoryProvider = Provider<AssistantRepository>(
  (ref) => AssistantRepositoryImpl(
    remote: ref.watch(remoteAssistantProvider),
    local: ref.watch(localAssistantProvider),
    keyStore: ref.watch(apiKeyStoreProvider),
    cache: ref.watch(assistantCacheProvider),
  ),
);

// --- Domain layer ----------------------------------------------------------

final askAssistantProvider = Provider<AskAssistant>(
  (ref) => AskAssistant(
    ref.watch(assistantRepositoryProvider),
    const BuildAssistantPrompt(),
  ),
);

// --- Presentation layer ----------------------------------------------------

/// Status API key untuk banner mode (dibaca ulang setelah simpan/hapus).
final assistantKeyStatusProvider = FutureProvider<bool>((ref) async {
  final result = await ref.watch(assistantRepositoryProvider).keyStatus();
  return result.configured;
});

/// Simulasi offline/lokal yang deterministik untuk demo dan screenshot.
class ForceLocalNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;

  void set(bool value) => state = value;
}

final forceLocalProvider = NotifierProvider<ForceLocalNotifier, bool>(
  ForceLocalNotifier.new,
);

class AssistantState {
  const AssistantState({
    required this.messages,
    this.isSending = false,
    this.notice,
  });

  final List<AssistantMessage> messages;
  final bool isSending;

  /// Pesan kesalahan terakhir (ditampilkan sebagai banner di atas input).
  final String? notice;

  factory AssistantState.initial() {
    return AssistantState(
      messages: [
        AssistantMessage(
          role: AssistantRole.assistant,
          text:
              'Halo! Saya Asisten Kampus. Tanyakan seputar catatan, belajar, '
              'atau tips produktivitas. Jangan kirim NIK, nomor HP, alamat, '
              'email, atau password.',
          createdAt: DateTime.now(),
        ),
      ],
    );
  }

  AssistantState copyWith({
    List<AssistantMessage>? messages,
    bool? isSending,
    String? notice,
    bool clearNotice = false,
  }) {
    return AssistantState(
      messages: messages ?? this.messages,
      isSending: isSending ?? this.isSending,
      notice: clearNotice ? null : (notice ?? this.notice),
    );
  }
}

class SendFeedback {
  const SendFeedback({
    this.accepted = false,
    this.blockedMessage,
    this.error,
    this.title = 'Tidak dapat mengirim',
  });

  final bool accepted;
  final String? blockedMessage;
  final String? error;
  final String title;
}

class AssistantController extends Notifier<AssistantState> {
  final AssistantQuota _quota = AssistantQuota();

  @override
  AssistantState build() => AssistantState.initial();

  Future<SendFeedback> send(String raw) async {
    final question = raw.trim();
    if (question.isEmpty) {
      return const SendFeedback(
        blockedMessage: 'Tulis pertanyaan terlebih dahulu.',
        title: 'Pertanyaan kosong',
      );
    }
    if (state.isSending) {
      return const SendFeedback();
    }

    // Privacy guard dijalankan SEBELUM pesan masuk ke riwayat/API.
    final hit = detectSensitiveData(question);
    if (hit != null) {
      return SendFeedback(
        blockedMessage: hit.message,
        title: 'Data pribadi terdeteksi',
      );
    }

    if (_quota.exhausted) {
      return SendFeedback(
        blockedMessage:
            'Batas ${_quota.maxRequests} pertanyaan per sesi tercapai. '
            'Ini mitigasi biaya AI API. Tutup dan buka ulang aplikasi untuk '
            'memulai sesi baru.',
        title: 'Kuota sesi habis',
      );
    }
    _quota.consume();

    final history = List<AssistantMessage>.unmodifiable(state.messages);
    state = state.copyWith(
      messages: [...state.messages, AssistantMessage.user(question)],
      isSending: true,
      clearNotice: true,
    );

    final result = await ref.read(askAssistantProvider)(
      history: history,
      question: question,
      forceOffline: ref.read(forceLocalProvider),
    );

    final failure = result.failure;
    if (failure != null) {
      state = state.copyWith(isSending: false, notice: failure.message);
      return SendFeedback(accepted: true, error: failure.message);
    }

    final reply = result.reply;
    if (reply == null) {
      const message = 'Asisten tidak mengembalikan jawaban. Coba lagi.';
      state = state.copyWith(isSending: false, notice: message);
      return const SendFeedback(accepted: true, error: message);
    }

    state = state.copyWith(
      messages: [
        ...state.messages,
        AssistantMessage.assistant(
          reply.text,
          source: reply.source,
          note: reply.note,
        ),
      ],
      isSending: false,
      clearNotice: true,
    );
    return const SendFeedback(accepted: true);
  }

  void clearChat() {
    _quota.reset();
    state = AssistantState.initial();
  }

  Future<String?> saveApiKey(String apiKey) async {
    final failure = await ref
        .read(assistantRepositoryProvider)
        .saveApiKey(apiKey);
    ref.invalidate(assistantKeyStatusProvider);
    return failure?.message;
  }

  Future<String?> clearApiKey() async {
    final failure = await ref.read(assistantRepositoryProvider).clearApiKey();
    ref.invalidate(assistantKeyStatusProvider);
    return failure?.message;
  }
}

final assistantProvider = NotifierProvider<AssistantController, AssistantState>(
  AssistantController.new,
);
