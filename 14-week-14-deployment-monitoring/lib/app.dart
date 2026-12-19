import 'package:material_ui/material_ui.dart';

import 'domain/telemetry_controller.dart';
import 'presentation/pages/home_shell.dart';
import 'presentation/theme/palette.dart';

/// Akar aplikasi Beta Pulse.
class BetaPulseApp extends StatelessWidget {
  const BetaPulseApp({super.key, required this.telemetry});

  final TelemetryController telemetry;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Beta Pulse',
      debugShowCheckedModeBanner: false,
      theme: buildBetaPulseTheme(),
      home: HomeShell(telemetry: telemetry),
    );
  }
}
