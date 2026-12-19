import 'package:material_ui/material_ui.dart';

/// Palet hangat Beta Pulse: oranye bata, navy, dan krem.
class Palette {
  Palette._();

  static const background = Color(0xFFFFF8F1);
  static const surface = Colors.white;
  static const ink = Color(0xFF1F2937);
  static const muted = Color(0xFF6B7280);
  static const slate = Color(0xFF475569);
  static const line = Color(0xFFF0E2D4);

  static const primary = Color(0xFFC2410C);
  static const primaryDark = Color(0xFF7C2D12);
  static const primarySoft = Color(0xFFFFEDD5);
  static const primaryBorder = Color(0xFFFDBA74);

  static const navy = Color(0xFF1E293B);
  static const navySoft = Color(0xFF334155);

  static const success = Color(0xFF15803D);
  static const successSoft = Color(0xFFDCFCE7);
  static const warning = Color(0xFFB45309);
  static const warningSoft = Color(0xFFFEF3C7);
  static const danger = Color(0xFFB91C1C);
  static const dangerSoft = Color(0xFFFEE2E2);
  static const info = Color(0xFF1D4ED8);
  static const infoSoft = Color(0xFFDBEAFE);
}

ThemeData buildBetaPulseTheme() {
  final colorScheme =
      ColorScheme.fromSeed(
        seedColor: Palette.primary,
        brightness: Brightness.light,
      ).copyWith(
        primary: Palette.primary,
        secondary: Palette.navy,
        surface: Palette.surface,
        error: Palette.danger,
      );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: Palette.background,
  );

  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: Palette.ink,
      displayColor: Palette.ink,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Palette.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(46),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Palette.primaryDark,
        backgroundColor: Palette.surface,
        side: const BorderSide(color: Palette.primaryBorder),
        minimumSize: const Size.fromHeight(46),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Palette.primaryDark,
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Palette.surface,
      indicatorColor: Palette.primarySoft,
      height: 72,
      labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 11,
          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          color: selected ? Palette.primaryDark : Palette.muted,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith<IconThemeData>((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? Palette.primaryDark : Palette.muted,
        );
      }),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Palette.navy,
      contentTextStyle: const TextStyle(
        color: Colors.white,
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Palette.surface,
      surfaceTintColor: Colors.transparent,
    ),
  );
}
