import 'package:flutter_test/flutter_test.dart';
import 'package:week11_performance/core/failures.dart';
import 'package:week11_performance/features/assistant/domain/entities/assistant_message.dart';
import 'package:week11_performance/features/assistant/domain/entities/assistant_reply.dart';
import 'package:week11_performance/features/assistant/domain/repositories/assistant_repository.dart';
import 'package:week11_performance/features/assistant/domain/usecases/ask_assistant.dart';
import 'package:week11_performance/features/assistant/domain/usecases/build_assistant_prompt.dart';

class FakeAssistantRepository implements AssistantRepository {
  FakeAssistantRepository({this.reply, this.failure, this.configured = false});

  final AssistantReply? reply;
  final Failure? failure;
  final bool configured;
  final List<String> questions = [];

  @override
  Future<({AssistantReply? reply, Failure? failure})> ask({
    required AssistantPrompt prompt,
    required String question,
    required bool forceOffline,
  }) async {
    questions.add(question);
    return (reply: reply, failure: failure);
  }

  @override
  Future<({bool configured, Failure? failure})> keyStatus() async {
    return (configured: configured, failure: null);
  }

  @override
  Future<Failure?> saveApiKey(String apiKey) async => null;

  @override
  Future<Failure?> clearApiKey() async => null;
}

void main() {
  group('AskAssistant', () {
    test('pertanyaan kosong ditolak tanpa memanggil repository', () async {
      final repo = FakeAssistantRepository();
      final result = await AskAssistant(
        repo,
        const BuildAssistantPrompt(),
      ).call(history: const [], question: '   ', forceOffline: false);
      expect(result.failure, isA<ValidationFailure>());
      expect(repo.questions, isEmpty);
    });

    test('data pribadi disamarkan? ditolak sebelum repository', () async {
      final repo = FakeAssistantRepository();
      final result = await AskAssistant(repo, const BuildAssistantPrompt())
          .call(
            history: const [],
            question: 'NIK saya 3573012345678901',
            forceOffline: false,
          );
      expect(result.failure, isA<ValidationFailure>());
      expect(repo.questions, isEmpty);
    });

    test('pertanyaan valid diteruskan ke repository', () async {
      final repo = FakeAssistantRepository(
        reply: AssistantReply(
          text: 'jawaban',
          source: AssistantReplySource.gemini,
        ),
      );
      final result = await AskAssistant(
        repo,
        const BuildAssistantPrompt(),
      ).call(history: const [], question: 'Apa itu KRS?', forceOffline: false);
      expect(result.failure, isNull);
      expect(result.reply!.text, 'jawaban');
      expect(repo.questions.single, 'Apa itu KRS?');
    });

    test('kegagalan dari repository diteruskan', () async {
      final repo = FakeAssistantRepository(failure: const NetworkFailure('x'));
      final result = await AskAssistant(
        repo,
        const BuildAssistantPrompt(),
      ).call(history: const [], question: 'Halo', forceOffline: false);
      expect(result.failure, isA<NetworkFailure>());
    });
  });
}
