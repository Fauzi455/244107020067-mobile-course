import 'package:flutter_test/flutter_test.dart';
import 'package:week11_performance/features/assistant/domain/usecases/assistant_quota.dart';

void main() {
  group('AssistantQuota', () {
    test('consume mengurangi remaining', () {
      final quota = AssistantQuota(maxRequests: 2);
      expect(quota.remaining, 2);
      expect(quota.consume(), isTrue);
      expect(quota.remaining, 1);
      expect(quota.used, 1);
    });

    test('consume gagal setelah habis', () {
      final quota = AssistantQuota(maxRequests: 1);
      expect(quota.consume(), isTrue);
      expect(quota.exhausted, isTrue);
      expect(quota.consume(), isFalse);
      expect(quota.remaining, 0);
    });

    test('reset mengembalikan kuota', () {
      final quota = AssistantQuota(maxRequests: 2);
      quota.consume();
      quota.consume();
      quota.reset();
      expect(quota.remaining, 2);
      expect(quota.exhausted, isFalse);
    });
  });
}
