import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Abstraksi proteksi layar sensitif (FLAG_SECURE di Android).
abstract interface class ScreenGuard {
  String get label;

  bool get isSupported;

  Future<void> enable();

  Future<void> disable();
}

/// Dipakai pada web: tidak ada padanan FLAG_SECURE yang bisa dijamin.
class NoopScreenGuard implements ScreenGuard {
  const NoopScreenGuard();

  @override
  String get label => 'Tidak berlaku di web';

  @override
  bool get isSupported => false;

  @override
  Future<void> enable() async {}

  @override
  Future<void> disable() async {}
}

/// Memanggil MethodChannel yang diimplementasikan di MainActivity.kt.
class AndroidScreenGuard implements ScreenGuard {
  const AndroidScreenGuard();

  static const MethodChannel channel = MethodChannel(
    'id.polinema.jti.amanah/security',
  );

  @override
  String get label => 'FLAG_SECURE (Android)';

  @override
  bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<void> enable() => _invoke('enableSecureScreen');

  @override
  Future<void> disable() => _invoke('disableSecureScreen');

  Future<void> _invoke(String method) async {
    if (!isSupported) {
      return;
    }
    try {
      await channel.invokeMethod<bool>(method);
    } on MissingPluginException {
      // Channel belum terpasang (misalnya pada test): abaikan dengan aman.
    } on PlatformException {
      // Kegagalan platform tidak boleh membuat aplikasi crash.
    }
  }
}

/// Memilih implementasi sesuai platform tanpa mengimpor dart:io.
ScreenGuard createScreenGuard() {
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return const AndroidScreenGuard();
  }
  return const NoopScreenGuard();
}
