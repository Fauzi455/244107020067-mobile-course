import 'package:flutter_test/flutter_test.dart';
import 'package:week11_performance/features/assistant/data/datasources/local_assistant_datasource.dart';

void main() {
  const local = LocalAssistantDataSource();

  test('pertanyaan Clean Architecture dijawab dari aturan lokal', () {
    final answer = local.answer('Apa itu Clean Architecture?');
    expect(answer, contains('Clean Architecture'));
  });

  test('pencocokan tidak membedakan huruf besar kecil', () {
    final answer = local.answer('APA ITU CLEAN ARCHITECTURE?');
    expect(answer, contains('Clean Architecture'));
  });

  test('pertanyaan tidak dikenal memakai fallback default', () {
    final answer = local.answer('Resep nasi goreng');
    expect(answer, contains('Mode lokal'));
  });

  test('salam dijawab ramah', () {
    final answer = local.answer('Halo');
    expect(answer, contains('Halo'));
  });
}
