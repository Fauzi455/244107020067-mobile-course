import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/screen_guard.dart';
import 'data/secure_session_vault.dart';
import 'data/session_vault.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Build perangkat memakai Keystore/Keychain. Web demo sengaja memakai vault
  // memori sesi agar jujur: web tidak memiliki Keystore Android.
  final SessionVault vault = kIsWeb
      ? MemorySessionVault()
      : const SecureSessionVault(
          FlutterSecureStorage(
            aOptions: AndroidOptions(storageNamespace: 'amanah_vault'),
          ),
        );

  runApp(AmanahApp(vault: vault, screenGuard: createScreenGuard()));
}
