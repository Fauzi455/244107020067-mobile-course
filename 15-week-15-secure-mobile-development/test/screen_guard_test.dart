import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week15_secure_mobile/core/screen_guard.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('id.polinema.jti.amanah/security');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    messenger.setMockMethodCallHandler(channel, null);
  });

  group('AndroidScreenGuard', () {
    test('memakai nama channel yang sama dengan MainActivity.kt', () {
      expect(
        AndroidScreenGuard.channel.name,
        'id.polinema.jti.amanah/security',
      );
      expect(const AndroidScreenGuard().isSupported, isTrue);
      expect(const AndroidScreenGuard().label, 'FLAG_SECURE (Android)');
    });

    test('enable dan disable memanggil metode native yang benar', () async {
      final calls = <String>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        return true;
      });
      const guard = AndroidScreenGuard();

      await guard.enable();
      await guard.disable();

      expect(calls, <String>['enableSecureScreen', 'disableSecureScreen']);
    });

    test('MissingPluginException diabaikan tanpa crash', () async {
      messenger.setMockMethodCallHandler(channel, null);
      const guard = AndroidScreenGuard();

      await expectLater(guard.enable(), completes);
      await expectLater(guard.disable(), completes);
    });

    test('PlatformException diabaikan tanpa crash', () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        throw PlatformException(code: 'ERR_KEAMANAN', message: 'uji');
      });
      const guard = AndroidScreenGuard();

      await expectLater(guard.enable(), completes);
    });

    test('tidak memanggil channel di luar Android', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final calls = <String>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        return true;
      });
      const guard = AndroidScreenGuard();

      expect(guard.isSupported, isFalse);
      await guard.enable();
      await guard.disable();

      expect(calls, isEmpty);
    });
  });

  group('NoopScreenGuard', () {
    test(
      'jujur menyatakan tidak didukung dan tidak melakukan apa pun',
      () async {
        const guard = NoopScreenGuard();

        expect(guard.isSupported, isFalse);
        expect(guard.label, 'Tidak berlaku di web');
        await expectLater(guard.enable(), completes);
        await expectLater(guard.disable(), completes);
      },
    );
  });

  group('createScreenGuard', () {
    test('memilih AndroidScreenGuard di Android', () {
      expect(createScreenGuard(), isA<AndroidScreenGuard>());
    });

    test('memilih NoopScreenGuard di platform lain', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;

      expect(createScreenGuard(), isA<NoopScreenGuard>());
    });
  });
}
