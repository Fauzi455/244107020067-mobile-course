// Entry point aplikasi Week 10 - lanjutan Clean Notes dari Week 9.
//
// Perubahan dari Minggu 9: satu fitur AI baru (Asisten Kampus) dengan Gemini,
// secure storage untuk API key, privacy guard, kuota sesi, cache, dan fallback
// lokal. Bootstrap, tema, dan rute lama tidak diubah.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/settings/presentation/providers/settings_providers.dart';
import 'routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Composition root: satu container dipakai seluruh aplikasi.
  final container = ProviderContainer();
  try {
    // Catat waktu terakhir dibuka (side effect bootstrap, tanpa logika bisnis
    // sehingga cukup repository — tidak perlu use case).
    await container.read(settingsRepositoryProvider).markOpenedNow();
  } catch (_) {
    // Diabaikan: preferensi bersifat opsional dan tidak boleh menggagalkan start.
  }

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const CleanNotesApp(),
    ),
  );
}

class CleanNotesApp extends ConsumerWidget {
  const CleanNotesApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = ref.watch(darkModeProvider);
    return MaterialApp.router(
      title: 'Week 10 - Asisten Kampus AI',
      debugShowCheckedModeBanner: false,
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      routerConfig: appRouter,
    );
  }
}
