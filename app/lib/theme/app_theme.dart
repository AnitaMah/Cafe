import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens for the Clay Bento direction — unbranded, so no café name
/// or city lives in this file.
class AppColors {
  AppColors._();

  /// Page background — dark cocoa.
  static const background = Color(0xFF2B2017);

  /// Card / section surface, one step up from [background].
  static const surface = Color(0xFF352819);

  /// A second surface step, for nested or elevated panels.
  static const surface2 = Color(0xFF3F2F1E);

  /// Primary text color on dark surfaces.
  static const cream = Color(0xFFF8EFE0);

  /// Secondary text, dividers, and unselected bottom-nav items.
  static const tan = Color(0xFFBBA98D);

  /// Brand-neutral accent — "Add" buttons, the active bottom-nav item,
  /// the active category chip.
  static const accent = Color(0xFFFF7A5C);

  /// Text color used on top of [accent] fills.
  static const accentInk = Color(0xFF2E0F06);

  /// Hairline color for dividers and unfilled chip borders.
  static const line = Color(0xFF4A3A26);

  /// The five "gumdrop" tile colors, cycled across menu categories.
  static const clayYellow = Color(0xFFF4C24D);
  static const clayMint = Color(0xFF8FD9B6);
  static const clayBerry = Color(0xFFF0638F);
  static const clayLilac = Color(0xFFB9A6FF);
  static const clayCoral = Color(0xFFFF7A5C);

  /// Dark text color used on top of the light clay tile fills.
  static const clayInk = Color(0xFF241A10);

  /// The clay cycle, in display order. Index by `categoryIndex % length`.
  static const clayCycle = [clayYellow, clayMint, clayBerry, clayLilac, clayCoral];
}

/// Builds the app's [ThemeData].
///
/// Dark-only by design — there's no light theme to switch to — so [theme]
/// is the single source the app shell uses.
class AppTheme {
  AppTheme._();

  /// The app's theme: [AppColors] tokens, Fredoka for display text
  /// (headings, prices, the app bar title), and Work Sans for body text.
  static ThemeData get theme {
    final displayFont = GoogleFonts.fredoka();
    final bodyFont = GoogleFonts.workSans();

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        surface: AppColors.background,
        primary: AppColors.accent,
        secondary: AppColors.tan,
        onSurface: AppColors.cream,
        onPrimary: AppColors.accentInk,
      ),
    );

    return base.copyWith(
      textTheme: base.textTheme
          .apply(
            bodyColor: AppColors.cream,
            displayColor: AppColors.cream,
            fontFamily: bodyFont.fontFamily,
          )
          .copyWith(
            displayLarge: displayFont.copyWith(
              fontSize: 40,
              fontWeight: FontWeight.w600,
              color: AppColors.cream,
            ),
            headlineMedium: displayFont.copyWith(
              fontSize: 28,
              fontWeight: FontWeight.w600,
              color: AppColors.cream,
            ),
            titleLarge: displayFont.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: AppColors.accent,
            ),
          ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.cream,
        elevation: 0,
        titleTextStyle: displayFont.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
          color: AppColors.cream,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.background,
        selectedItemColor: AppColors.accent,
        unselectedItemColor: AppColors.tan,
        type: BottomNavigationBarType.fixed,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.accentInk,
          textStyle: bodyFont.copyWith(fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.cream,
          side: const BorderSide(color: AppColors.line),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: AppColors.line.withValues(alpha: 0.6),
        thickness: 1,
      ),
    );
  }
}
