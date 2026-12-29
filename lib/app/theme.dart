import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// T20 Kiganjani design tokens — modern wallet-style fintech, brand blue
/// #001CED. Google Sans is the target family; the google_fonts package does
/// not ship it, so Inter (the documented fallback) is used throughout.
class AppColors {
  AppColors._();

  // Brand
  static const Color brand = Color(0xFF001CED);
  static const Color brandDark = Color(0xFF0012A8);
  static const Color brandLight = Color(0xFF4A5CFF);
  static const Color brandDeep = Color(0xFF0A1AA6);
  static const Color brandMid = Color(0xFF5565FF);
  static const Color brandPale = Color(0xFFB4BEFF);
  static const Color brandBack = Color(0xFF6F7FFF);
  static const Color brandTint = Color(0xFFEEF1FF);

  // Surfaces (light)
  static const Color canvas = Color(0xFFF0F1F4);
  static const Color card = Color(0xFFFFFFFF);
  static const Color tile = Color(0xFFE9EBEF);
  static const Color border = Color(0xFFE8ECF2);

  // Text (light)
  static const Color textPrimary = Color(0xFF101828);
  static const Color textSecondary = Color(0xFF667085);
  static const Color textMuted = Color(0xFF98A2B3);

  // Semantic
  static const Color success = Color(0xFF12B76A);
  static const Color successText = Color(0xFF067647);
  static const Color warning = Color(0xFFF79009);
  static const Color warningText = Color(0xFFB54708);
  static const Color error = Color(0xFFF04438);
  static const Color errorText = Color(0xFFB42318);
  static const Color info = Color(0xFF2E90FA);

  /// Backwards-compatible alias — the spec renamed danger → error.
  static const Color danger = error;

  /// Backwards-compatible aliases for the old surface tokens.
  static const Color brandSurface = brandTint;
  static const Color surface = canvas;

  // Wallet hero palette
  static const Color walletFrontA = Color(0xFFB4BEFF);
  static const Color walletFrontB = Color(0xFF5565FF);
  static const Color walletBodyA = Color(0xFF1F36F6);
  static const Color walletBodyB = Color(0xFF0A1AA6);

  // Dark theme
  static const Color darkBg = Color(0xFF0B0F1A);
  static const Color darkSurface = Color(0xFF141A2B);
  static const Color darkCard = Color(0xFF1A2238);
  static const Color darkTextPrimary = Color(0xFFF1F4FF);
  static const Color darkTextSecondary = Color(0xFF94A0BD);
  static const Color darkBorder = Color(0xFF243052);

  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4A5CFF), Color(0xFF001CED), Color(0xFF0A1AA6)],
    stops: [0.0, 0.55, 1.0],
  );

  static const LinearGradient brandGradientDark = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2A3BD4), Color(0xFF001CED), Color(0xFF08128F)],
  );

  static const LinearGradient walletBodyGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [walletBodyA, walletBodyB],
    stops: [0.0, 1.0],
  );

  static const LinearGradient walletFrontGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [walletFrontA, walletFrontB],
  );
}

/// Theme-aware color shortcuts so widgets don't repeat isDark ternaries.
extension AppThemeContext on BuildContext {
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  Color get textPrimaryColor =>
      isDarkMode ? AppColors.darkTextPrimary : AppColors.textPrimary;
  Color get textSecondaryColor =>
      isDarkMode ? AppColors.darkTextSecondary : AppColors.textSecondary;
  Color get borderColor => isDarkMode ? AppColors.darkBorder : AppColors.border;
  Color get cardColor => isDarkMode ? AppColors.darkCard : AppColors.card;
  Color get canvasColor => isDarkMode ? AppColors.darkBg : AppColors.canvas;
  Color get tileColor => isDarkMode ? AppColors.darkSurface : AppColors.tile;
  Color get tintColor =>
      isDarkMode ? AppColors.brandTint.withValues(alpha: 0.15) : AppColors.brandTint;

  /// Brand accent that stays readable in both themes — the deep brand blue
  /// is too dark on dark surfaces, so dark mode uses the lighter variant.
  Color get accentColor =>
      isDarkMode ? AppColors.brandLight : AppColors.brand;

  /// Semantic colours adjusted for the current brightness so status text
  /// keeps WCAG AA contrast (never rely on colour alone — pair with a label).
  Color get successColor =>
      isDarkMode ? AppColors.success : AppColors.successText;
  Color get warningColor =>
      isDarkMode ? AppColors.warning : AppColors.warningText;
  Color get errorColor =>
      isDarkMode ? AppColors.error : AppColors.errorText;

  /// Standard white card with the spec shadow: 0 4 14 rgba(16,24,40,.05).
  BoxDecoration cardDecoration({double radius = AppRadii.card}) {
    return BoxDecoration(
      color: cardColor,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: isDarkMode
          ? const []
          : const [
              BoxShadow(
                color: Color(0x0D101828), // rgba(16,24,40,.05)
                blurRadius: 14,
                offset: Offset(0, 4),
              ),
            ],
      border: isDarkMode
          ? Border.all(color: AppColors.darkBorder)
          : null,
    );
  }
}

class AppRadii {
  AppRadii._();
  static const double card = 22;
  static const double cardSmall = 18;
  static const double button = 30; // pill
  static const double sheet = 32;
  static const double input = 14;
  static const double chip = 16;
  static const double hero = 32;
}

class AppSpacing {
  AppSpacing._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20; // screen padding
  static const double xxl = 24;
  static const double xxxl = 32;
}

class AppMotion {
  AppMotion._();
  static const Duration fast = Duration(milliseconds: 120); // state changes
  static const Duration normal = Duration(milliseconds: 240); // transitions
  static const Curve easeOut = Curves.easeOutCubic;
  static const double pressScale = 0.98;
}

ThemeData buildLightTheme() {
  final base = ThemeData.light(useMaterial3: true);
  final textTheme = GoogleFonts.interTextTheme(base.textTheme).apply(
    bodyColor: AppColors.textPrimary,
    displayColor: AppColors.textPrimary,
  );

  return base.copyWith(
    scaffoldBackgroundColor: AppColors.canvas,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.brand,
      primary: AppColors.brand,
      surface: AppColors.card,
      error: AppColors.error,
    ),
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.canvas,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: GoogleFonts.inter(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.card,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.card,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.input),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.input),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.input),
        borderSide: BorderSide(
          color: AppColors.brand.withValues(alpha: 0.2),
          width: 2,
        ),
      ),
      // Primary ring at 20% opacity reads as a soft focus halo.
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.input),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.input),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      hintStyle: const TextStyle(color: AppColors.textSecondary),
      labelStyle: const TextStyle(color: AppColors.textSecondary),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.brand,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(54),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.button),
        ),
        textStyle: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        elevation: 0,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        minimumSize: const Size.fromHeight(54),
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.button),
        ),
        textStyle: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.brand,
        textStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: AppColors.card,
      selectedColor: AppColors.brand,
      labelStyle: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700),
      side: const BorderSide(color: AppColors.border),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.chip),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.border, thickness: 1),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.sheet),
        ),
      ),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: AppColors.brand,
      unselectedLabelColor: AppColors.textSecondary,
      indicatorColor: AppColors.brand,
      labelStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700),
      unselectedLabelStyle:
          GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
    ),
    progressIndicatorTheme:
        const ProgressIndicatorThemeData(color: AppColors.brand),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
  );
}

ThemeData buildDarkTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  final textTheme = GoogleFonts.interTextTheme(base.textTheme).apply(
    bodyColor: AppColors.darkTextPrimary,
    displayColor: AppColors.darkTextPrimary,
  );

  return base.copyWith(
    scaffoldBackgroundColor: AppColors.darkBg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.brandLight,
      brightness: Brightness.dark,
      primary: AppColors.brandLight,
      surface: AppColors.darkSurface,
      error: AppColors.error,
    ),
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.darkBg,
      foregroundColor: AppColors.darkTextPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: GoogleFonts.inter(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColors.darkTextPrimary,
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.darkCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
        side: const BorderSide(color: AppColors.darkBorder),
      ),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.darkSurface,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.input),
        borderSide: const BorderSide(color: AppColors.darkBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.input),
        borderSide: const BorderSide(color: AppColors.darkBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.input),
        borderSide: const BorderSide(color: AppColors.brandLight, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.input),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      hintStyle: const TextStyle(color: AppColors.darkTextSecondary),
      labelStyle: const TextStyle(color: AppColors.darkTextSecondary),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.brandLight,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(54),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.button),
        ),
        textStyle: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        elevation: 0,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.darkTextPrimary,
        minimumSize: const Size.fromHeight(54),
        side: const BorderSide(color: AppColors.darkBorder),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.button),
        ),
        textStyle: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.brandLight,
        textStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: AppColors.darkSurface,
      selectedColor: AppColors.brand,
      labelStyle: GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColors.darkTextPrimary,
      ),
      side: const BorderSide(color: AppColors.darkBorder),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.chip),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.darkCard,
      contentTextStyle: GoogleFonts.inter(
        color: AppColors.darkTextPrimary,
        fontSize: 14,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: AppColors.brandLight,
      unselectedLabelColor: AppColors.darkTextSecondary,
      indicatorColor: AppColors.brandLight,
      labelStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700),
      unselectedLabelStyle:
          GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
    ),
    dividerTheme:
        const DividerThemeData(color: AppColors.darkBorder, thickness: 1),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.darkSurface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.sheet),
        ),
      ),
    ),
    progressIndicatorTheme:
        const ProgressIndicatorThemeData(color: AppColors.brandLight),
  );
}
