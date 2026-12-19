// Entry point Rilis Board — Week 13 (CI/CD Automation).
//
// Aplikasi kecil satu layar dengan tiga tab untuk memperlihatkan alur
// pipeline, artefak release, dan aturan versioning/rahasia. Logika pipeline
// dan versi dipisahkan dari widget agar dapat diuji dan direplikasi di CI.

import 'package:material_ui/material_ui.dart';

import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ReleaseBoardApp());
}
