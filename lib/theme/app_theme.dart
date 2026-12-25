import 'package:flutter/material.dart';

class AppColors {
  static const cream = Color(0xFFF3EBDA);
  static const ink = Color(0xFF111111);
  static const blue = Color(0xFF1F4FB5);
  static const orange = Color(0xFFE8472B);
  static const yellow = Color(0xFFF8B52B);
  static const muted = Color(0xFF6B6558);
}

class AppTheme {
  static TextStyle display(double size, {Color color = AppColors.ink}) =>
      TextStyle(
        fontFamily: 'ArchivoBlack',
        fontWeight: FontWeight.w900,
        fontSize: size,
        height: 1.0,
        letterSpacing: -0.5,
        color: color,
      );

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.blue,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.ink,
      onPrimary: AppColors.cream,
      secondary: AppColors.orange,
      onSecondary: AppColors.cream,
      tertiary: AppColors.blue,
      surface: AppColors.cream,
      onSurface: AppColors.ink,
      primaryContainer: AppColors.yellow,
      onPrimaryContainer: AppColors.ink,
      surfaceContainerHighest: const Color(0xFFE6DCC6),
      error: AppColors.orange,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.cream,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.cream,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: display(22),
        iconTheme: const IconThemeData(color: AppColors.ink),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.ink,
          foregroundColor: AppColors.cream,
          minimumSize: const Size.fromHeight(52),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle:
              const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.5),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.ink,
          minimumSize: const Size.fromHeight(52),
          side: const BorderSide(color: AppColors.ink, width: 2),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle:
              const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.5),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.ink,
        inactiveTrackColor: AppColors.ink.withValues(alpha: 0.15),
        thumbColor: AppColors.orange,
        overlayColor: AppColors.orange.withValues(alpha: 0.2),
        trackHeight: 6,
      ),
      chipTheme: const ChipThemeData(
        backgroundColor: AppColors.yellow,
        side: BorderSide(color: AppColors.ink, width: 2),
        shape: StadiumBorder(),
        labelStyle:
            TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink),
      ),
      dividerTheme:
          const DividerThemeData(color: AppColors.ink, thickness: 2),
      progressIndicatorTheme:
          const ProgressIndicatorThemeData(color: AppColors.orange),
    );
  }
}