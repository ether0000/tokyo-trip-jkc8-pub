import 'package:flutter/material.dart';

/// ── JKC8 設計 Token（復古徽章風）──────────────────────────────
/// 色票直接取自 logo：深森林綠 / 舊紙張黃 / 磚紅 / 卡其金
class AppColors {
  AppColors._();

  // Primary — 深森林綠
  static const primary = Color(0xFF2D5A3D);
  static const primaryLight = Color(0xFF3D6B4F);
  static const primaryDark = Color(0xFF1E3D2B);

  // Background — 舊紙張黃（米色）
  static const background = Color(0xFFF5EACF);
  static const surface = Color(0xFFF0E4BC);
  static const surfaceCard = Color(0xFFFAF2DC);

  // Accent — 磚紅
  static const accent = Color(0xFFC04A35);
  static const accentLight = Color(0xFFD4614A);

  // Secondary — 卡其金
  static const secondary = Color(0xFFB09230);
  static const secondaryLight = Color(0xFFC8A84B);

  // Text
  static const textPrimary = Color(0xFF1E2D22);
  static const textSecondary = Color(0xFF4A5E4F);
  static const textMuted = Color(0xFF7A8C7E);

  // Outline / divider
  static const outline = Color(0xFF2D5A3D);
  static const divider = Color(0xFFD4C49A);
}

/// ── 全域 ThemeData ─────────────────────────────────────────────
ThemeData buildAppTheme() {
  const fontFamily = 'Serif'; // fallback serif 帶舊報紙感

  return ThemeData(
    useMaterial3: true,
    fontFamily: fontFamily,
    colorScheme: ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primary,
      onPrimary: AppColors.surfaceCard,
      secondary: AppColors.secondary,
      onSecondary: AppColors.surfaceCard,
      error: AppColors.accent,
      onError: Colors.white,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
    ),
    scaffoldBackgroundColor: AppColors.background,

    // ── AppBar ──
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.surfaceCard,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: AppColors.surfaceCard,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
      ),
    ),

    // ── Card ──
    cardTheme: CardThemeData(
      color: AppColors.surfaceCard,
      elevation: 2,
      shadowColor: AppColors.primary.withOpacity(0.25),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.divider, width: 1.2),
      ),
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
    ),

    // ── ElevatedButton ──
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.surfaceCard,
        elevation: 3,
        shadowColor: AppColors.primary.withOpacity(0.4),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(50), // 全膠囊
        ),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    ),

    // ── OutlinedButton ──
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.primary, width: 2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(50),
        ),
      ),
    ),

    // ── FloatingActionButton ──
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.accent,
      foregroundColor: Colors.white,
      elevation: 4,
      shape: CircleBorder(),
    ),

    // ── BottomNavigationBar ──
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.primary,
      selectedItemColor: AppColors.secondaryLight,
      unselectedItemColor: AppColors.surfaceCard,
      selectedLabelStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
      unselectedLabelStyle: TextStyle(fontSize: 11),
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),

    // ── InputDecoration ──
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceCard,
      labelStyle: const TextStyle(color: AppColors.textSecondary),
      hintStyle: const TextStyle(color: AppColors.textMuted),
      prefixIconColor: AppColors.primary,
      suffixIconColor: AppColors.primary,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.divider, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.divider, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
    ),

    // ── Divider ──
    dividerTheme: const DividerThemeData(
      color: AppColors.divider,
      thickness: 1,
      space: 0,
    ),

    // ── Chip ──
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surface,
      labelStyle: const TextStyle(color: AppColors.textPrimary, fontSize: 12),
      side: const BorderSide(color: AppColors.divider),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
    ),

    // ── ListTile ──
    listTileTheme: const ListTileThemeData(
      tileColor: Colors.transparent,
      iconColor: AppColors.primary,
    ),

    // ── Icon ──
    iconTheme: const IconThemeData(color: AppColors.primary),

    // ── SnackBar ──
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.primaryDark,
      contentTextStyle: const TextStyle(color: AppColors.surfaceCard),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      behavior: SnackBarBehavior.floating,
    ),
  );
}
