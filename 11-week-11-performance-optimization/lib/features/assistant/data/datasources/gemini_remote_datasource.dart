// GEMINI REMOTE DATASOURCE (data layer).
//
// Satu-satunya tempat yang tahu bentuk JSON Gemini. Tidak ada widget, tidak
// ada state UI. API key hanya dikirim sebagai query parameter HTTPS dan tidak
// pernah ditulis ke log.
//
// Error sengaja dilempar sebagai exception data; repository menangkapnya dan
// beralih ke jawaban lokal supaya UI tetap bisa dipakai.

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/usecases/build_assistant_prompt.dart';

class AiApiException implements Exception {
  const AiApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract class AssistantRemoteDataSource {
  Future<String> generate(AssistantPrompt prompt, String apiKey);
}

class GeminiRemoteDataSource implements AssistantRemoteDataSource {
  GeminiRemoteDataSource({
    required this.client,
    this.model = 'gemini-2.5-flash',
    this.timeout = const Duration(seconds: 25),
  });

  final http.Client client;
  final String model;
  final Duration timeout;

  @override
  Future<String> generate(AssistantPrompt prompt, String apiKey) async {
    final uri = Uri.https(
      'generativelanguage.googleapis.com',
      '/v1beta/models/$model:generateContent',
      {'key': apiKey},
    );

    final payload = <String, dynamic>{
      'systemInstruction': {
        'parts': [
          {'text': prompt.system},
        ],
      },
      'contents': [
        for (final turn in prompt.turns)
          {
            'role': turn.role,
            'parts': [
              {'text': turn.text},
            ],
          },
      ],
      'generationConfig': {
        'temperature': 0.4,
        'topP': 0.9,
        'maxOutputTokens': 320,
      },
    };

    final response = await client
        .post(
          uri,
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode(payload),
        )
        .timeout(timeout);

    if (response.statusCode != 200) {
      throw AiApiException(_errorMessage(response));
    }

    return parseGeminiResponse(response.body);
  }

  /// Mengambil pesan error pendek tanpa membocorkan URL (yang memuat key).
  String _errorMessage(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final error = decoded['error'];
        if (error is Map<String, dynamic>) {
          final message = error['message'];
          if (message is String && message.isNotEmpty) {
            return 'HTTP ${response.statusCode}: $message';
          }
        }
      }
    } catch (_) {
      // Abaikan body yang bukan JSON.
    }
    return 'HTTP ${response.statusCode}';
  }
}

/// Parser respons Gemini, dipisah agar bisa diuji tanpa jaringan.
String parseGeminiResponse(String body) {
  final decoded = jsonDecode(body);
  if (decoded is! Map<String, dynamic>) {
    throw const FormatException('Respons AI bukan objek JSON.');
  }

  final candidates = decoded['candidates'];
  if (candidates is! List || candidates.isEmpty) {
    throw const FormatException('Respons AI tidak memiliki kandidat.');
  }

  final first = candidates.first;
  if (first is! Map<String, dynamic>) {
    throw const FormatException('Format kandidat tidak dikenal.');
  }

  final content = first['content'];
  if (content is! Map<String, dynamic>) {
    throw const FormatException('Kandidat tidak memiliki content.');
  }

  final parts = content['parts'];
  if (parts is! List) {
    throw const FormatException('Kandidat tidak memiliki parts.');
  }

  final buffer = StringBuffer();
  for (final part in parts) {
    if (part is Map<String, dynamic> && part['text'] is String) {
      buffer.write(part['text'] as String);
    }
  }

  final text = buffer.toString().trim();
  if (text.isEmpty) {
    throw const FormatException('Respons AI kosong.');
  }
  return text;
}
