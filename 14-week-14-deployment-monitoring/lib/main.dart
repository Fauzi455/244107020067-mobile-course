import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/firebase_telemetry_gateway.dart';
import 'domain/telemetry_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Gateway Firebase mencoba inisialisasi default (butuh google-services.json
  // atau firebase_options.dart). Bila belum tersedia, controller beralih ke
  // mode log lokal dan aplikasi tetap berjalan.
  final telemetry = TelemetryController(gateway: FirebaseTelemetryGateway());
  await telemetry.initialize();

  runApp(BetaPulseApp(telemetry: telemetry));
}
