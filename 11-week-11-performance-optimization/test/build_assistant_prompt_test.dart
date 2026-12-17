import 'package:flutter_test/flutter_test.dart';
import 'package:week11_performance/features/assistant/domain/entities/assistant_message.dart';
import 'package:week11_performance/features/assistant/domain/usecases/build_assistant_prompt.dart';

void main() {
  group('BuildAssistantPrompt', () {
    test('system prompt tetap dan bukan dari input pengguna', () {
      final prompt = const BuildAssistantPrompt().call(
        history: const [],
        question: 'Halo',
      );
      expect(prompt.system, contains('Asisten Kampus'));
      expect(prompt.system, isNot(contains('Halo')));
    });

    test('pertanyaan terbaru ditambahkan sebagai turn user terakhir', () {
      final prompt = const BuildAssistantPrompt().call(
        history: const [],
        question: 'Apa itu KRS?',
      );
      expect(prompt.turns.last.role, 'user');
      expect(prompt.turns.last.text, 'Apa itu KRS?');
    });

    test('riwayat dibatasi maxHistory', () {
      final history = List.generate(
        10,
        (i) => AssistantMessage.user('pesan $i'),
      );
      final prompt = const BuildAssistantPrompt(maxHistory: 3)
          .call(history: history, question: 'baru');
      // 3 riwayat + 1 pertanyaan baru
      expect(prompt.turns, hasLength(4));
      expect(prompt.turns.first.text, 'pesan 7');
    });

    test('role riwayat asisten dipetakan ke model', () {
      final history = [
        AssistantMessage.assistant(
          'jawaban',
          source: AssistantReplySource.localFallback,
        ),
      ];
      final prompt = const BuildAssistantPrompt().call(
        history: history,
        question: 'lanjut',
      );
      expect(prompt.turns.first.role, 'model');
    });
  });
}
