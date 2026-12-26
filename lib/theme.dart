import 'package:flutter/material.dart';

/// Токены приложения. «Лабораторная тетрадь»: тёплая бумага, графитовые
/// чернила и два акцента — для силы действия и силы противодействия.
class AppColors {
  AppColors._();

  static const bg = Color(0xFFF4EFE4);
  static const surface = Color(0xFFFCFAF4);
  static const ink = Color(0xFF1D1C19);
  static const muted = Color(0xFF5B564C);
  static const border = Color(0xFFDDD5C5);
  static const track = Color(0xFFE6DFD0);

  /// Сила действия F₁₂ (на тело B).
  static const action = Color(0xFFB23A0C);

  /// Сила противодействия F₂₁ (на тело A).
  static const reaction = Color(0xFF0A6B7A);

  /// Момент импульса / положительный итог.
  static const ok = Color(0xFF2C6A37);
}

class Gaps {
  Gaps._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
}

class Radii {
  Radii._();

  static const double card = 16;
  static const double pill = 28;
}

class Shadows {
  Shadows._();

  static const List<BoxShadow> low = [
    BoxShadow(color: Color(0x0F1D1C19), blurRadius: 2, offset: Offset(0, 1)),
  ];

  static const List<BoxShadow> high = [
    BoxShadow(color: Color(0x1A1D1C19), blurRadius: 18, offset: Offset(0, 8)),
  ];
}

class AppTheme {
  AppTheme._();

  static const String displayFamily = 'Literata';
  static const String textFamily = 'Golos Text';

  static TextTheme textTheme() {
    const display = TextStyle(fontFamily: displayFamily, color: AppColors.ink);
    const text = TextStyle(fontFamily: textFamily, color: AppColors.ink);
    return TextTheme(
      displayLarge: display.copyWith(
        fontSize: 40,
        height: 1.08,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
      ),
      displayMedium: display.copyWith(
        fontSize: 30,
        height: 1.12,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
      ),
      headlineSmall: display.copyWith(
        fontSize: 22,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      titleLarge: text.copyWith(
        fontSize: 18,
        height: 1.25,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: text.copyWith(
        fontSize: 15,
        height: 1.3,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: text.copyWith(fontSize: 16, height: 1.5, fontWeight: FontWeight.w400),
      bodyMedium: text.copyWith(fontSize: 14, height: 1.5, fontWeight: FontWeight.w400),
      bodySmall: text.copyWith(fontSize: 12, height: 1.45, color: AppColors.muted),
      labelLarge: text.copyWith(
        fontSize: 13,
        height: 1.2,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
      labelSmall: text.copyWith(
        fontSize: 11,
        height: 1.2,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
        color: AppColors.muted,
      ),
    );
  }

  static ThemeData build() {
    final base = ThemeData(useMaterial3: true, brightness: Brightness.light);
    final texts = textTheme();
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: const ColorScheme.light(
        primary: AppColors.ink,
        onPrimary: AppColors.surface,
        secondary: AppColors.action,
        onSecondary: Color(0xFFFFFFFF),
        surface: AppColors.surface,
        onSurface: AppColors.ink,
        outline: AppColors.border,
        error: AppColors.action,
      ),
      textTheme: texts,
      iconTheme: const IconThemeData(color: AppColors.ink, size: 22),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.bg,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: texts.titleLarge,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.border, thickness: 1, space: 1),
      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.ink,
        inactiveTrackColor: AppColors.track,
        thumbColor: AppColors.ink,
        overlayColor: AppColors.ink.withValues(alpha: 0.08),
        trackHeight: 4,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.ink,
          foregroundColor: AppColors.surface,
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.pill)),
          textStyle: const TextStyle(
            fontFamily: textFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.ink,
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          side: const BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.pill)),
          textStyle: const TextStyle(
            fontFamily: textFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.ink,
        contentTextStyle: TextStyle(fontFamily: textFamily, color: AppColors.surface),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
