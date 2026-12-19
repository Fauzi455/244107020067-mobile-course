import 'package:flutter_test/flutter_test.dart';
import 'package:week14_deployment/core/firebase_telemetry_gateway.dart';

void main() {
  test(
    'gateway Firebase gagal dengan aman tanpa konfigurasi platform',
    () async {
      final gateway = FirebaseTelemetryGateway();

      expect(gateway.isInitialized, isFalse);

      final ready = await gateway.initialize();

      expect(ready, isFalse);
      expect(gateway.isInitialized, isFalse);
    },
  );
}
