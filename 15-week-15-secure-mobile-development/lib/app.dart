import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'core/app_config.dart';
import 'core/screen_guard.dart';
import 'data/session_vault.dart';
import 'presentation/pages/home_shell.dart';
import 'presentation/theme/palette.dart';

class AmanahApp extends StatelessWidget {
  const AmanahApp({
    super.key,
    required this.vault,
    required this.screenGuard,
    this.config,
    this.clock,
    this.random,
  });

  final SessionVault vault;
  final ScreenGuard screenGuard;
  final AppConfig? config;
  final DateTime Function()? clock;
  final Random? random;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Amanah',
      debugShowCheckedModeBanner: false,
      theme: buildAmanahTheme(),
      home: HomeShell(
        vault: vault,
        screenGuard: screenGuard,
        config: config ?? AppConfig.fromEnvironment(),
        clock: clock,
        random: random,
      ),
    );
  }
}
