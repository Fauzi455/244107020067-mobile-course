import 'package:flutter_test/flutter_test.dart';
import 'package:week11_performance/features/assistant/data/datasources/gemini_remote_datasource.dart';

void main() {
  group('parseGeminiResponse', () {
    test('mengambil teks dari kandidat pertama', () {
      const body = '''
      {
        "candidates": [
          {
            "content": {
              "parts": [
                {"text": "Halo dari Gemini."}
              ]
            }
          }
        ]
      }
      ''';
      expect(parseGeminiResponse(body), 'Halo dari Gemini.');
    });

    test('gabung beberapa parts', () {
      const body = '''
      {
        "candidates": [
          {
            "content": {
              "parts": [
                {"text": "Bagian satu. "},
                {"text": "Bagian dua."}
              ]
            }
          }
        ]
      }
      ''';
      expect(parseGeminiResponse(body), 'Bagian satu. Bagian dua.');
    });

    test('respons tanpa kandidat melempar FormatException', () {
      const body = '{"candidates": []}';
      expect(() => parseGeminiResponse(body), throwsA(isA<FormatException>()));
    });

    test('respons kosong melempar FormatException', () {
      const body = '''
      {
        "candidates": [
          {"content": {"parts": [{"text": "   "}]}}
        ]
      }
      ''';
      expect(() => parseGeminiResponse(body), throwsA(isA<FormatException>()));
    });
  });
}
