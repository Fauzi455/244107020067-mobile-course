import 'package:material_ui/material_ui.dart';

/// Palet gelap Amanah: ink navy, mint, dan aksen amber.
abstract final class AmanahColors {
  static const Color ink = Color(0xFF071523);
  static const Color inkSoft = Color(0xFF0A1B2D);
  static const Color panel = Color(0xFF0F2439);
  static const Color panelAlt = Color(0xFF14304A);
  static const Color mint = Color(0xFF3DDC97);
  static const Color mintDeep = Color(0xFF0E6B4F);
  static const Color amber = Color(0xFFF4C95D);
  static const Color danger = Color(0xFFF87171);
  static const Color blue = Color(0xFF60A5FA);
  static const Color text = Color(0xFFF3F7FB);
  static const Color muted = Color(0xFFA9BED2);
  static const Color border = Color(0xFF244766);
}

ThemeData buildAmanahTheme() {
  final colorScheme =
      ColorScheme.fromSeed(
        seedColor: AmanahColors.mint,
        brightness: Brightness.dark,
      ).copyWith(
        primary: AmanahColors.mint,
        onPrimary: AmanahColors.ink,
        secondary: AmanahColors.amber,
        surface: AmanahColors.panel,
        error: AmanahColors.danger,
      );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: AmanahColors.ink,
  );

  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: AmanahColors.text,
      displayColor: AmanahColors.text,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AmanahColors.mint,
        foregroundColor: AmanahColors.ink,
        disabledBackgroundColor: AmanahColors.panelAlt,
        disabledForegroundColor: AmanahColors.muted,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AmanahColors.text,
        backgroundColor: AmanahColors.panel,
        side: const BorderSide(color: AmanahColors.border),
        minimumSize: const Size.fromHeight(46),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AmanahColors.muted,
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AmanahColors.inkSoft,
      indicatorColor: AmanahColors.mint.withValues(alpha: 0.18),
      height: 72,
      labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 10.5,
          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          color: selected ? AmanahColors.mint : AmanahColors.muted,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith<IconThemeData>((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? AmanahColors.mint : AmanahColors.muted,
        );
      }),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AmanahColors.panelAlt,
      contentTextStyle: const TextStyle(
        color: AmanahColors.text,
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
