import 'package:material_ui/material_ui.dart';

import 'domain/pipeline_controller.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/theme/palette.dart';

/// Akar aplikasi Rilis Board.
class ReleaseBoardApp extends StatelessWidget {
  const ReleaseBoardApp({super.key, this.pipelineController});

  /// Opsional agar pengujian dapat menyuntikkan controller dengan jeda palsu.
  final PipelineController? pipelineController;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rilis Board — Week 13',
      debugShowCheckedModeBanner: false,
      theme: buildReleaseBoardTheme(),
      home: HomePage(pipelineController: pipelineController),
    );
  }
}

ThemeData buildReleaseBoardTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: Palette.teal,
    brightness: Brightness.light,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: const Color(0xFFF2F7FA),
    splashFactory: InkSparkle.splashFactory,
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: const Color(0xFFCFFAFE),
      elevation: 0,
      height: 70,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 11.5,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? Palette.teal : Palette.muted,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          size: 22,
          color: selected ? Palette.teal : Palette.muted,
        );
      }),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        textStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        visualDensity: VisualDensity.compact,
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
    ),
  );
}
