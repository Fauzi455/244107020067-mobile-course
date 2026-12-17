// Entry point Papan Tugas — Week 12 (Testing & Quality Assurance).
//
// Aplikasi sengaja kecil: satu layar, satu alur utama. Tujuannya agar setiap
// aturan bisnis, interaksi widget, dan alur integrasi dapat diperiksa dengan
// pengujian yang jelas — bukan mengejar jumlah fitur.

import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/repositories/in_memory_task_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Composition root: satu-satunya tempat implementasi repository dipilih.
  runApp(TaskQualityApp(repository: InMemoryTaskRepository.seeded()));
}
