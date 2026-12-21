import 'package:flutter/material.dart';

/// Palette et thème exacts repris de `frontend/src/styles.css` et `landing.css`.
class AppColors {
  AppColors._();

  static const Color dark = Color(0xFF0E2A1F);
  static const Color green = Color(0xFF1F8A5B);
  static const Color greenHover = Color(0xFF187049);
  static const Color mint = Color(0xFF8BE0B4);
  static const Color light = Color(0xFFEAF3EE);
  static const Color softGreen = Color(0xFFDFF3E8);
  static const Color softGreenHover = Color(0xFFCDEEDB);
  static const Color unreadBg = Color(0xFFF3FBF6);
  static const Color grey = Color(0xFF5B6B63);
  static const Color textBody = Color(0xFF52645B);
  static const Color textDesc = Color(0xFF65766C);
  static const Color headingDark = Color(0xFF183C2B);
  static const Color border = Color(0xFFC8D8CF);
  static const Color cardBorder = Color(0xFFE5EEE8);
  static const Color divider = Color(0xFFEEF2EF);
  static const Color boxBorder = Color(0xFFD9E2DC);
  static const Color error = Color(0xFFC2410C);
  static const Color errorBg = Color(0xFFFFF1EA);
  static const Color dangerSolid = Color(0xFFDC2626);
  static const Color warnBorder = Color(0xFFB7791F);
  static const Color completBg = Color(0xFFFFF4D6);
  static const Color completText = Color(0xFF8A6100);
  static const Color notifRed = Color(0xFFD93025);
  static const Color white = Colors.white;
}

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.green,
        primary: AppColors.green,
        onPrimary: Colors.white,
        surface: AppColors.white,
        onSurface: AppColors.dark,
        error: AppColors.error,
      ),
      scaffoldBackgroundColor: AppColors.light,
      fontFamily: 'Segoe UI',
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.dark,
        elevation: 1,
        shadowColor: Color(0x140E2A1F),
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.cardBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.green, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.error),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.green,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.green,
          side: const BorderSide(color: AppColors.green),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.green,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      dividerColor: AppColors.divider,
    );
  }
}
